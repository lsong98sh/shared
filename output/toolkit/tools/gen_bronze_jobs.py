"""Generate 02-bronze-jobs for a product project.

One notebook per ingestion job. Table names are environment-neutral (logical_db);
the physical MySQL database is resolved at run time from framework.t_connection,
so the SAME script runs in sit / uat / prd.

Modes (from mapping.incremental_strategy, overridable per row):
  watermark_merge      T1/T2  ↑ 水位窗口 + Delta MERGE
  append_create_time   T4     按创建时间追增（只追加）
  full_overwrite       T3/T5/T6 每晚全量覆盖

Usage: python gen_bronze_jobs.py [legacy|sap]
"""
from __future__ import annotations

import csv
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve()
INGEST_TRANSFORMS = json.loads(
    (HERE.parents[1] / "contracts/ingest-transforms.json").read_text(encoding="utf-8"))
MSF = HERE.parents[1]
ROOT = HERE.parents[2]
CONTRACTS = MSF / "contracts"
REF = MSF / "refernces" / "业务库脚本"

PROJECTS = {"legacy": ROOT / "old", "new": ROOT / "new"}

MODE_BY_STRATEGY = {
    "WATERMARK_MERGE": ("watermark_merge", False),
    "WATERMARK_MERGE_VERIFY": ("watermark_merge", True),   # 需求：原全量改为增量；配周对账兜底
    "WATERMARK_INSERT_ONLY": ("watermark_merge", False),   # 9 个作业都有主键 -> 用 MERGE 保幂等
    "WATERMARK_CANDIDATE": ("full_overwrite", False),
    "FULL_ONLY_NO_TS": ("full_overwrite", False),
    "FULL_ONLY_NO_PK": ("full_overwrite", False),
}

CREATE = re.compile(r"CREATE TABLE `(?P<db>[^`]+)`\.`(?P<tb>[^`]+)` \((?P<body>.*?)\) ENGINE", re.S)
COL = re.compile(r"`(?P<name>[^`]+)`\s+(?P<type>[A-Za-z]+(?:\([^)]*\))?)", re.S)
SKIP = ("PRIMARY KEY", "UNIQUE ", "KEY ", "INDEX ", "CONSTRAINT ", "FULLTEXT ", "FOREIGN KEY")


def parse_ref() -> dict[tuple[str, str], list[tuple[str, str, str]]]:
    """(db, table) -> [(original_name, name_lower, base_type)]"""
    out: dict[tuple[str, str], list[tuple[str, str, str]]] = {}
    for system in ("PAMS", "BME"):
        for f in (REF / system).glob("*-schema-*.sql"):
            text = f.read_text(encoding="utf-8", errors="replace")
            for m in CREATE.finditer(text):
                cols = []
                for chunk in re.split(r"(?<=\)),(?=`)|,(?=`)", m.group("body")):
                    chunk = chunk.strip()
                    if not chunk or chunk.upper().startswith(SKIP):
                        continue
                    cm = COL.match(chunk)
                    if cm:
                        mt = cm.group("type").lower()
                        cols.append((cm.group("name"), cm.group("name").lower(),
                                     mt.split("(")[0].strip()))
                out[(m.group("db"), m.group("tb"))] = cols
    return out


NUMERIC = {"bigint", "int", "integer", "mediumint", "smallint", "tinyint", "decimal", "numeric"}


def shard_column(pks: list[str], cols: list[tuple[str, str, str]]) -> str | None:
    """Only a single numeric PK can be range-sharded; string PKs would full-scan per partition."""
    if len(pks) != 1:
        return None
    typ = {low: mt for _, low, mt in cols}.get(pks[0].lower())
    return pks[0].lower() if typ in NUMERIC else None


PY_TEMPLATE = '''# ---------------------------------------------------------------------------
# key      : @@KEY@@
# job      : @@JOB@@
# layer    : bronze
# variant  : @@VARIANT@@
# target   : @@SCHEMA@@.@@TABLE@@
# source   : logical_db=@@LOGICAL@@  mysql_table=@@MYSQL_TABLE@@
# mode     : @@MODE@@
# strategy : @@STRATEGY@@
# watermark: @@WATERMARK@@
# pk       : @@PK@@
# columns  : @@NCOL@@  (源列，另加 _ingested_at / _batch_id)
# ---------------------------------------------------------------------------
# 由 tools/gen_bronze_jobs.py 生成，请勿手改。
# 环境无关：表名用逻辑域，物理库运行期从 framework.t_connection 解析。
# ---------------------------------------------------------------------------

# Parameters  (Fabric pipeline 通过 baseParameters 覆盖)
ENV         = "sit"          # 目前只有 sit
MAPPING_KEY = "@@KEY@@"      # 到 framework.t_table_mapping 查：源库/源表/目标表/主键/水位/策略

# 逐列覆盖表达式（是 SQL 表达式，不便入库，留在代码里）
COL_OVERRIDE = @@COL_OVERRIDE@@
'''

PY_BODY = '''
# ===========================================================================
# 0  环境解析：逻辑库 -> 物理库 + 凭据
# ===========================================================================
from pyspark.sql import functions as F
import datetime as dt

_batch_id = spark.conf.get("ds_batch_id", "manual-" + dt.datetime.now().strftime("%Y%m%d%H%M%S"))

# --- 表映射：源库 / 源表 / 目标 schema / 目标表 全部来自配置表，代码里不写死 -------
_m = (spark.sql(f"""
    SELECT logical_db, source_table, target_schema, target_table,
           watermark_col, primary_keys, strategy, src_filter,
           num_partitions, reconcile
    FROM framework.t_table_mapping
    WHERE env = '{ENV}' AND mapping_key = '{MAPPING_KEY}' AND is_enabled
""").first())

if _m is None:
    raise RuntimeError(
        f"framework.t_table_mapping 缺少 env={ENV} mapping_key={MAPPING_KEY} 的配置")

(LOGICAL_DB, MYSQL_TABLE, TARGET_SCHEMA, TARGET_TABLE,
 WATERMARK_COL, _pk, _STRATEGY, SRC_FILTER,
 NUM_PARTITIONS, RECONCILE) = _m

# 配置里存的是策略码（T1–T6），落地要的是实现名；这里做唯一一次归一化。
_MODE_BY_STRATEGY = {
    "WATERMARK_MERGE":         "watermark_merge",
    "WATERMARK_MERGE_VERIFY":  "watermark_merge",
    "WATERMARK_CANDIDATE":     "watermark_merge",
    "WATERMARK_INSERT_ONLY":   "watermark_merge",
    "FULL_ONLY_NO_TS":         "full_overwrite",
    "FULL_ONLY_NO_PK":         "full_overwrite",
}
_S = str(_STRATEGY or "").strip().upper()
if _S not in _MODE_BY_STRATEGY:
    raise RuntimeError(
        f"未知 strategy={_STRATEGY!r}（mapping_key={MAPPING_KEY}），"
        f"可选：{sorted(_MODE_BY_STRATEGY)}")
MODE = _MODE_BY_STRATEGY[_S]

TARGET = f"{TARGET_SCHEMA}.{TARGET_TABLE}"          # $schema$_$table
PRIMARY_KEYS = [c.strip() for c in (_pk or "").split(",") if c.strip()]
NUM_PARTITIONS = int(NUM_PARTITIONS or 1)
RECONCILE = bool(RECONCILE)
SRC_FILTER = SRC_FILTER or ""

_row = (spark.sql(f"""
    SELECT physical_db, host, port, user_name, key_vault, secret_name, jdbc_options
    FROM framework.t_connection
    WHERE env = '{ENV}' AND logical_db = '{LOGICAL_DB}' AND is_enabled
""").first())

if _row is None:
    raise RuntimeError(f"framework.t_connection 缺少 env={ENV} logical_db={LOGICAL_DB} 的配置")

PHYS_DB, HOST, PORT, DB_USER, KEY_VAULT, SECRET, OPTS = _row
JDBC_URL = f"jdbc:mysql://{HOST}:{PORT}/{PHYS_DB}?{OPTS or ''}"
DB_PWD = mssparkutils.credentials.getSecret(KEY_VAULT, SECRET)

def _read(dbtable, **extra):
    r = (spark.read.format("jdbc")
         .option("url", JDBC_URL).option("dbtable", dbtable)
         .option("user", DB_USER).option("password", DB_PWD)
         .option("fetchsize", "10000")
         .option("driver", "com.mysql.cj.jdbc.Driver"))
    for k, v in extra.items():
        r = r.option(k, str(v))
    # MySQL 驱动返回列名保留 DDL 原始大小写；bronze 一律小写，否则漂移审计全是误报
    _df = r.load()
    return _df.toDF(*[c.lower() for c in _df.columns])

def _scalar(sql):
    return _read(f"({sql}) AS q").first()[0]

def _last_watermark():
    """水位来源：优先 framework.control_t_ingestion_state，缺失时回退到目标表 MAX。

    R-5.6 要求以持久化状态为准；但首轮基线跑完状态行才写入，所以必须有回退，
    否则一次状态表被清空就会把整个表重新全量拉一遍。
    """
    try:
        r = spark.sql(f"""
            SELECT last_watermark FROM framework.control_t_ingestion_state
            WHERE lakehouse_schema = '{TARGET_SCHEMA}'
              AND table_name = '{TARGET_TABLE}'
              AND variant = '@@VARIANT@@'
        """).first()
        if r is not None and r["last_watermark"] is not None:
            print(f"[watermark] 来自 control_t_ingestion_state: {r['last_watermark']}")
            return r["last_watermark"]
    except Exception as e:
        print(f"[WARN] control_t_ingestion_state 不可读，回退目标表 MAX: {e}")
    v = spark.sql(f"SELECT MAX(`{WATERMARK_COL}`) AS wm FROM {TARGET}").first()["wm"]
    if v is not None:
        print(f"[watermark] 来自目标表 MAX: {v}")
    return v

print(f"[{ENV}] {LOGICAL_DB}.{MYSQL_TABLE} -> {TARGET}  mode={MODE}  batch={_batch_id}")
'''

PY_WATERMARK = '''
# ===========================================================================
# 1  水位窗口
# ===========================================================================
last_wm = _last_watermark()
high_wm = _scalar(f"SELECT MAX(`{WATERMARK_COL}`) FROM `{PHYS_DB}`.`{MYSQL_TABLE}`")

if high_wm is None:
    print("源表水位为空，跳过本轮")
    dbutils.notebook.exit("SKIP_EMPTY_SOURCE")

if last_wm is None:
    print("目标表为空 -> 本轮按全量建立基线")
    MODE = "full_overwrite"
else:
    LOW = last_wm - dt.timedelta(seconds=@@LOOKBACK@@)   # 回退，防边界并发漏读
    print(f"水位窗口 [{LOW} , {high_wm}]  (回退 @@LOOKBACK@@s)")

# ===========================================================================
# 2  读取（窗口内）
# ===========================================================================
_pred = (f"`{WATERMARK_COL}` >= '{{LOW.strftime('%Y-%m-%d %H:%M:%S')}}' "
         f"AND `{WATERMARK_COL}` <= '{{high_wm.strftime('%Y-%m-%d %H:%M:%S')}}'") if last_wm else "1=1"
df = _read(f"(SELECT * FROM `{PHYS_DB}`.`{MYSQL_TABLE}` WHERE {_pred}) AS t")
'''

PY_FULL = '''
# ===========================================================================
# 1  全量读取（按数值主键分片并行；无合适主键则单分区）
# ===========================================================================
_shard = @@SHARD_COL@@          # None 表示不分片（非数值主键 / 无主键）

if _shard:
    lo = _scalar(f"SELECT MIN(`{_shard}`) FROM `{PHYS_DB}`.`{MYSQL_TABLE}`")
    hi = _scalar(f"SELECT MAX(`{_shard}`) FROM `{PHYS_DB}`.`{MYSQL_TABLE}`")
    if lo is None or lo == hi:
        df = _read(f"`{PHYS_DB}`.`{MYSQL_TABLE}`")
    else:
        df = _read(f"`{PHYS_DB}`.`{MYSQL_TABLE}`",
                   partitionColumn=_shard, numPartitions=NUM_PARTITIONS,
                   lowerBound=lo, upperBound=hi)
else:
    # 分片列必须数值/日期且为索引前导列，否则 N 分区 = N 次全表扫描
    df = _read(f"`{PHYS_DB}`.`{MYSQL_TABLE}`")
'''

PY_APPEND = '''
# ===========================================================================
# 1  按创建时间追增（只追加，不 MERGE）
# ===========================================================================
last_ct = _last_watermark()
high_ct = _scalar(f"SELECT MAX(`{WATERMARK_COL}`) FROM `{PHYS_DB}`.`{MYSQL_TABLE}`")

if high_ct is None:
    dbutils.notebook.exit("SKIP_EMPTY_SOURCE")

if last_ct is None:
    print("目标表为空 -> 首轮全量")
    MODE = "full_overwrite"
    df = _read(f"`{PHYS_DB}`.`{MYSQL_TABLE}`")
else:
    HIGH = high_ct + dt.timedelta(seconds=1)
    # 严格 > ：边界秒的行上一轮已入湖，用 >= 会重复追加（T4 靠每周全量重校准兜底）
    pred = (f"`{WATERMARK_COL}` >  '{{last_ct.strftime('%Y-%m-%d %H:%M:%S')}}' "
            f"AND `{WATERMARK_COL}` <  '{{HIGH.strftime('%Y-%m-%d %H:%M:%S')}}'")
    print(f"追增窗口 [{last_ct} , {HIGH})")
    df = _read(f"(SELECT * FROM `{PHYS_DB}`.`{MYSQL_TABLE}` WHERE {{pred}}) AS t")
'''

PY_WRITE = '''
# ===========================================================================
# 3  写入
# ===========================================================================
if SRC_FILTER:
    df = df.filter(SRC_FILTER)
if COL_OVERRIDE:
    for _c, _e in COL_OVERRIDE.items():
        df = df.withColumn(_c, F.expr(_e))

df = (df.withColumn("_ingested_at", F.current_timestamp())
        .withColumn("_batch_id", F.lit(_batch_id)))

# --- 列漂移审计（不阻塞）---
_snapshot = @@SNAPSHOT_LIST@@
_actual = [c for c in df.columns if not c.startswith("_")]
_added = [c for c in _actual if c not in _snapshot]
_lost = [c for c in _snapshot if c not in _actual]
if _added or _lost:
    (spark.createDataFrame([(dt.datetime.now(), TARGET_SCHEMA, TARGET_TABLE, "@@VARIANT@@",
                             len(_snapshot), len(_actual), ",".join(_added), ",".join(_lost))],
        "run_at timestamp, lakehouse_schema string, table_name string, variant string, "
        "snapshot_cols int, actual_cols int, added_cols string, dropped_cols string")
     .write.mode("append").saveAsTable("framework.audit_bronze_schema_drift"))
    print(f"schema 漂移: +{_added} -{_lost}")

# --- 落表 ---
if MODE == "full_overwrite":
    (df.write.mode("overwrite").option("overwriteSchema", "true").saveAsTable(TARGET))
elif MODE == "append_create_time":
    df.write.mode("append").saveAsTable(TARGET)
elif MODE == "watermark_merge":
    df.createOrReplaceTempView("_src")
    _on = " AND ".join([f"t.`{k}` = s.`{k}`" for k in PRIMARY_KEYS])
    spark.sql(f"""
        MERGE INTO {TARGET} t USING _src s ON {_on}
        WHEN MATCHED THEN UPDATE SET *
        WHEN NOT MATCHED THEN INSERT *
    """)
else:
    raise ValueError(f"unknown MODE={MODE}")

_rows = df.count()
print(f"写入 {TARGET}: {_rows} 行, mode={MODE}")

# 增量 MERGE 删不掉"变成不满足过滤"的行，这里补一刀
if SRC_FILTER and MODE == "watermark_merge":
    _del = f"DELETE FROM {TARGET} WHERE NOT ({SRC_FILTER})"
    spark.sql(_del)
    print(f"过滤清理: {_del[:120]}")
'''

PY_STATE = '''
# ===========================================================================
# 4  水位推进（写成功之后才推进；失败不动水位）
# ===========================================================================
_new_wm = (df.agg(F.max(WATERMARK_COL)).first()[0]
           if WATERMARK_COL and MODE in ("watermark_merge", "append_create_time", "full_overwrite")
           else None)

if _new_wm is not None:
    _st = spark.createDataFrame(
        [(TARGET_SCHEMA, TARGET_TABLE, "@@VARIANT@@", WATERMARK_COL, _new_wm, dt.datetime.now(), "SUCCESS")],
        "lakehouse_schema string, table_name string, variant string, watermark_column string, "
        "last_watermark timestamp, last_run_at timestamp, last_status string")
    _st.createOrReplaceTempView("_st")
    spark.sql("""
        MERGE INTO framework.control_t_ingestion_state t USING _st s
        ON t.lakehouse_schema = s.lakehouse_schema
           AND t.table_name = s.table_name
           AND t.variant = s.variant
        WHEN MATCHED THEN UPDATE SET *
        WHEN NOT MATCHED THEN INSERT *
    """)
    print(f"水位推进 -> {_new_wm}")

# --- 周对账（T2 兜底：不感知物理删除，定期全量比对行数）---
# R-5.8/R-5.9：比对结果必须落审计表，并在漂移时告警（不能只 print）
if RECONCILE and MODE == "watermark_merge":
    _src_rows = _scalar(f"SELECT COUNT(*) FROM `{PHYS_DB}`.`{MYSQL_TABLE}`")
    _tgt_rows = spark.sql(f"SELECT COUNT(*) AS c FROM {TARGET}").first()["c"]
    _delta = _tgt_rows - _src_rows
    _status = "OK" if _delta == 0 else ("LAKE_MORE" if _delta > 0 else "LAKE_LESS")
    print(f"[RECONCILE] 源 {_src_rows} 行 / 湖 {_tgt_rows} 行 / 差 {_delta:+d} -> {_status}")
    (spark.createDataFrame(
        [(ENV, TARGET_SCHEMA, TARGET_TABLE, "@@VARIANT@@", int(_src_rows), int(_tgt_rows),
          int(_delta), _status, dt.datetime.now())],
        "env string, lakehouse_schema string, table_name string, variant string, "
        "src_rows long, tgt_rows long, delta long, status string, run_at timestamp")
     .write.mode("append").saveAsTable("framework.audit_bronze_reconcile"))
    if _status != "OK":
        _hint = ("湖内偏多：源端可能有物理删除，需全量重校准"
                 if _delta > 0 else "湖内偏少：水位窗口可能漏掉回填/迟到行")
        print(f"  [DRIFT] {_hint}（已写 framework.audit_bronze_reconcile）")

print("DONE", "@@KEY@@", "@@JOB@@")
'''


def render_py(row: dict, cols: list[tuple[str, str, str]], shard: str | None) -> str:
    mode, reconcile = MODE_BY_STRATEGY[row["incremental_strategy"]]
    n = len(cols)
    head = (PY_TEMPLATE
            .replace("@@KEY@@", row["key"])
            .replace("@@JOB@@", row["job"])
            .replace("@@VARIANT@@", row["variant"])
            .replace("@@SCHEMA@@", row["lakehouse_schema"])
            .replace("@@TABLE@@", row["lakehouse_table"])
            .replace("@@LOGICAL@@", row["logical_db"])
            .replace("@@MYSQL_TABLE@@", row["mysql_table"])
            .replace("@@MODE@@", mode)
            .replace("@@STRATEGY@@", row["incremental_strategy"])
    .replace("@@SRC_FILTER@@", _py_str((INGEST_TRANSFORMS.get(row["key"], {}) or {}).get("filter", "")))
    .replace("@@COL_OVERRIDE@@", json.dumps((INGEST_TRANSFORMS.get(row["key"], {}) or {}).get("overrides", {}), ensure_ascii=False))
            .replace("@@WATERMARK@@", (row["watermark_column"] or "").lower())
            .replace("@@PK@@", ", ".join(k.lower() for k in [k for k in re.split(r"[,|]", row["primary_keys"] or "") if k.strip()] if k) or "(无)")
            .replace("@@NCOL@@", str(n))
            .replace("@@PK_LIST@@", ", ".join(f'"{k.lower()}"' for k in [k for k in re.split(r"[,|]", row["primary_keys"] or "") if k.strip()] if k))
            .replace("@@NUMPART@@", "8" if shard else "1")
            .replace("@@RECONCILE@@", "True" if reconcile else "False"))

    if mode == "watermark_merge":
        body = PY_WATERMARK.replace("@@LOOKBACK@@", "300")
    elif mode == "append_create_time":
        body = PY_APPEND
    else:
        body = PY_FULL.replace("@@SHARD_COL@@", f'"{shard}"' if shard else "None")

    snap = ", ".join(f'"{c}"' for _, c, _ in cols)
    write = PY_WRITE
    for token, val in (
        ("@@SNAPSHOT_LIST@@", f"[{snap}]"),
        ("@@SCHEMA@@", row["lakehouse_schema"]),
        ("@@TABLE@@", row["lakehouse_table"]),
        ("@@VARIANT@@", row["variant"]),
    ):
        write = write.replace(token, val)

    state = PY_STATE
    for token, val in (
        ("@@SCHEMA@@", row["lakehouse_schema"]),
        ("@@TABLE@@", row["lakehouse_table"]),
        ("@@VARIANT@@", row["variant"]),
        ("@@KEY@@", row["key"]),
        ("@@JOB@@", row["job"]),
    ):
        state = state.replace(token, val)

    # fmt-safe: the templates above use {{ }} only where a runtime f-string needs it
    # PY_BODY 里也有 @@SCHEMA@@ / @@TABLE@@ / @@VARIANT@@（_last_watermark 用的），
    # 所以整串拼完之后要再替换一遍，否则状态表读条件永远是字面占位符。
    out = "\n".join([head, PY_BODY, body, write, state])
    for token, value in (
            ("@@SCHEMA@@", row["lakehouse_schema"]),
            ("@@TABLE@@", row["lakehouse_table"]),
            ("@@VARIANT@@", row["variant"]),
    ):
        out = out.replace(token, value)
    if "@@" in out:
        leftover = sorted(set(re.findall(r"@@\w+@@", out)))
        raise ValueError(f"{row['key']} 仍有未替换的占位符: {leftover}")
    return out.replace("{{", "{").replace("}}", "}")


def render_sql(row: dict, cols: list[tuple[str, str, str]]) -> str:
    lines = [
        "-- ---------------------------------------------------------------------------",
        f"-- key      : {row['key']}",
        f"-- job      : {row['job']}",
        "-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）",
        f"-- variant  : {row['variant']}",
        f"-- target   : {row['lakehouse_schema']}.{row['lakehouse_table']}",
        f"-- source   : logical_db={row['logical_db']}  mysql_table={row['mysql_table']}",
        f"-- columns  : {len(cols)}",
        "-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集",
        "-- ---------------------------------------------------------------------------",
    ]
    body = []
    for i, (orig, low, _t) in enumerate(cols):
        comma = "" if i == len(cols) - 1 else ","
        body.append(f"       `{orig}` AS `{low}`{comma}")
    lines += ["SELECT"] + body + [f"FROM `{row['mysql_table']}`;" ""]
    return "\n".join(lines) + "\n"


def ipynb(head: str, body: str, cells: list[tuple[str, str]]) -> str:
    def cell(src: str, kind: str = "code") -> dict:
        return {"cell_type": kind, "metadata": {},
                "source": src.splitlines(keepends=True),
                **({"outputs": [], "execution_count": None} if kind == "code" else {})}

    nb = {
        "cells": [cell(head, "markdown")] + [cell(s) for _, s in cells],
        "metadata": {
            "kernelspec": {"display_name": "Synapse PySpark", "name": "synapse_pyspark", "language": "Python"},
            "language_info": {"name": "python"},
            "dependencies": {"lakehouse": {"default_lakehouse_name": "", "default_lakehouse_workspace_id": ""}},
        },
        "nbformat": 4, "nbformat_minor": 5,
    }
    return json.dumps(nb, ensure_ascii=False, indent=1)


def split_cells(code: str) -> list[tuple[str, str]]:
    """One cell per '# ====' banner block."""
    blocks = re.split(r"\n(?=# ={10,})", code)
    out = []
    for b in blocks:
        b = b.strip("\n")
        if b:
            out.append(("code", b))
    return out


def _py_str(s: str) -> str:
    """把 SQL 片段安全地写进 Python 字符串字面量。"""
    return json.dumps(s, ensure_ascii=False)


def main() -> None:
    which = sys.argv[1] if len(sys.argv) > 1 else "legacy"
    if which not in PROJECTS:
        print(f"usage: gen_bronze_jobs.py [{'|'.join(PROJECTS)}]")
        sys.exit(2)

    project = PROJECTS[which]
    mapping = list(csv.DictReader((project / "10-mapping" / "mapping.csv").open(encoding="utf-8-sig")))
    ref = parse_ref()

    base = project / "02-bronze-jobs"
    for stale in base.rglob("*"):
        if stale.is_file() and stale.name != ".gitkeep":
            stale.unlink()

    rows = [r for r in mapping if r["layer"] == "bronze"]
    counts = Counter()
    missing = []
    index = []

    for r in rows:
        cols = ref.get((r["mysql_db"], r["mysql_table"]))
        if not cols:
            missing.append(f"{r['mysql_db']}.{r['mysql_table']}")
            continue

        mode, _ = MODE_BY_STRATEGY[r["incremental_strategy"]]
        pks = [k for k in [k for k in re.split(r"[,|]", r["primary_keys"] or "") if k.strip()] if k]
        shard = shard_column(pks, cols)

        code = render_py(r, cols, shard if mode == "full_overwrite" else None)
        sql = render_sql(r, cols)
        stem = f"{r['key']}__{r['job']}"

        sub = "incremental" if mode in ("watermark_merge", "append_create_time") else "full"
        d = base / sub
        d.mkdir(parents=True, exist_ok=True)
        (d / f"{stem}.py").write_text(code, encoding="utf-8")
        (d / f"{stem}.sql").write_text(sql, encoding="utf-8")

        head = (f"# {r['key']} · {r['job']}\n\n"
                f"| 项 | 值 |\n|---|---|\n"
                f"| 目标 | `{r['lakehouse_schema']}.{r['lakehouse_table']}` |\n"
                f"| 源 | `{r['logical_db']}.{r['mysql_table']}`（物理库运行期解析） |\n"
                f"| 模式 | **{mode}** |\n"
                f"| 策略 | {r['incremental_strategy']} |\n"
                f"| 主键 | {r['primary_keys'] or '（无，禁止 MERGE）'} |\n"
                f"| 水位列 | {r['watermark_column'] or '（无）'} |\n")
        (d / f"{stem}.ipynb").write_text(ipynb(head, code, split_cells(code)), encoding="utf-8")

        counts[mode] += 1
        index.append((r["key"], r["job"], sub, mode,
                      f"{r['lakehouse_schema']}.{r['lakehouse_table']}",
                      len(cols) + 2, r["incremental_strategy"]))

    idx = [f"# 02-bronze-jobs 索引 · {which}", "",
           f"{len(index)} 个作业：`incremental/` {counts['watermark_merge'] + counts['append_create_time']} 个，"
           f"`full/` {counts['full_overwrite']} 个。", "",
           "同一份脚本跑三个环境：表名用逻辑域，物理库由 `framework.t_connection` 解析。", "",
           "| key | job | 目录 | 模式 | 湖内表 | 列数 | 策略 |",
           "|---|---|---|---|---|---:|---|"]
    idx += [f"| {k} | `{j}` | {s}/ | {m} | `{t}` | {n} | {st} |"
            for k, j, s, m, t, n, st in index]
    (base / "00-index.md").write_text("\n".join(idx) + "\n", encoding="utf-8")

    print(f"[{which}] {len(index)} jobs -> {base.relative_to(ROOT).as_posix()}")
    print("   " + "  ".join(f"{k}={v}" for k, v in sorted(counts.items())))
    if missing:
        print(f"   ! 缺源列定义: {missing}")


if __name__ == "__main__":
    main()