"""Generate the remaining legacy layers:

  03-silver-ddl   column snapshots (CTAS governs; types inferred, marked TODO)
  05-gold-ddl     Delta DDL for the 22 report tables (from the MySQL contract)
  07-export-ddl   MySQL CREATE TABLE for the 22 *_mf tables
  08-export-jobs  PySpark JDBC writers (truncate + insert + row-count check)
"""
from __future__ import annotations

import csv
import sys
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

HERE = Path(__file__).resolve()
ROOT = HERE.parents[2]
MSF = ROOT / "toolkit"
_W = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1] in ("legacy", "sap", "new") else "legacy"
PROJ = (ROOT / "old" if _W == "sap"
        else ROOT / "new" if _W == "new"
        else ROOT / "old")
CONTRACTS = (PROJ / "contracts") if _W == "new" else (MSF / "contracts")

MYSQL_TO_SPARK = {
    "bigint": "BIGINT", "int": "INT", "mediumint": "INT", "smallint": "SMALLINT",
    "tinyint": "BYTE", "decimal": "DECIMAL", "float": "FLOAT", "double": "DOUBLE",
    "char": "STRING", "varchar": "STRING", "text": "STRING", "longtext": "STRING",
    "mediumtext": "STRING", "tinytext": "STRING", "json": "STRING", "enum": "STRING",
    "date": "DATE", "datetime": "TIMESTAMP", "timestamp": "TIMESTAMP", "time": "STRING",
    "year": "INT", "bit": "BIGINT", "blob": "BINARY", "longblob": "BINARY",
    "varbinary": "BINARY", "binary": "BINARY",
}


def spark_type(mysql_type: str) -> str:
    base = mysql_type.lower().split("(")[0].strip()
    sp = MYSQL_TO_SPARK.get(base, "STRING")
    m = re.search(r"\(([\d,\s]+)\)", mysql_type)
    if sp == "DECIMAL" and m:
        inner = m.group(1).replace(" ", "")
        if "," in inner:
            p, s = inner.split(",")[:2]
            return f"DECIMAL({p},{s})"
        return f"DECIMAL({inner},0)"
    return sp


# ------------------------------------------------------------------ 03 silver

SEL_END = re.compile(r"(?is)\n\s*FROM\b")


def _top_level_from(body: str) -> int:
    """Index of the FROM that closes the outer SELECT list."""
    depth, quote, i = 0, None, 0
    while i < len(body):
        ch = body[i]
        if quote:
            if ch == quote:
                quote = None
            elif ch == "\\":
                i += 1
        elif ch in "'\"":
            quote = ch
        elif ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        elif depth == 0 and re.match(r"(?i)\bfrom\b", body[i:i + 5]):
            return i
        i += 1
    return -1


def select_aliases(sql: str) -> list[str]:
    """Output column names of the first CREATE OR REPLACE ... AS SELECT."""
    m = re.search(r"(?is)CREATE OR REPLACE TABLE [\w.]+\s+USING DELTA AS\s*(SELECT|WITH)", sql)
    if not m:
        return []
    start = m.end() - len(m.group(1))
    body = sql[start:]
    # skip a leading WITH ... clause by finding the outer SELECT
    if m.group(1).upper() == "WITH":
        sel = re.search(r"(?i)\bSELECT\b", body)
        if not sel:
            return []
        body = body[sel.start():]
    else:
        body = "SELECT" + body[len("SELECT"):]
    f = _top_level_from(body)
    if f < 0:
        return []
    items = body[body.upper().index("SELECT") + 6:f]
    cols = []
    for item in split_top(items):
        item = item.strip()
        if not item:
            continue
        am = re.search(r"(?is)\s+AS\s+`?(\w+)`?\s*$", item)
        if am:
            cols.append(am.group(1).lower())
            continue
        # trailing bare identifier after the last token
        bm = re.match(r"(?is)^[\w.`]+$", item)
        if bm:
            cols.append(item.split(".")[-1].strip("`").lower())
        else:
            cols.append("")
    return cols


def split_top(s: str) -> list[str]:
    out, buf, depth, quote = [], [], 0, None
    for ch in s:
        if quote:
            buf.append(ch)
            if ch == quote:
                quote = None
            continue
        if ch in "'\"":
            quote = ch
            buf.append(ch)
        elif ch == "(":
            depth += 1
            buf.append(ch)
        elif ch == ")":
            depth -= 1
            buf.append(ch)
        elif ch == "," and depth == 0:
            out.append("".join(buf))
            buf = []
        else:
            buf.append(ch)
    if buf:
        out.append("".join(buf))
    return out


def type_index() -> dict[str, Counter]:
    """column name -> Counter of spark types, from bronze + report contracts."""
    idx: dict[str, Counter] = defaultdict(Counter)
    for sql in (PROJ / "01-bronze-ddl").rglob("*.sql"):
        if re.match(r"^\d\d-", sql.name):
            continue
        for name, typ in re.findall(r"^\s+`([^`]+)`\s+([A-Z]+(?:\(\d+,\d+\))?)", sql.read_text(encoding="utf-8"), re.M):
            if name.startswith("_"):
                continue
            idx[name][typ] += 1
    contract = json.loads((MSF / "contracts/report-contract.json").read_text(encoding="utf-8"))
    for cols in (contract.get("tables") or {}).values():
        for row in cols:
            idx[row[0].lower()][spark_type(row[2])] += 1
    return idx


def gen_silver_ddl(idx: dict[str, Counter]) -> int:
    """One DDL per table, not per job: a single job issues many CTAS statements."""
    base = PROJ / "03-silver-ddl"
    base.mkdir(parents=True, exist_ok=True)
    for f in base.glob("*"):
        if f.is_file() and f.name != ".gitkeep":
            f.unlink()

    TGT = re.compile(r"(?is)^\s*(?:CREATE\s+OR\s+REPLACE\s+TABLE|INSERT\s+INTO)\s+([\w.]+)")

    def stmts(text: str) -> list[str]:
        body = "\n".join(l for l in text.splitlines() if not l.strip().startswith("--"))
        out, buf, quote = [], [], None
        for ch in body:
            if quote:
                buf.append(ch)
                if ch == quote:
                    quote = None
                continue
            if ch in "'\"":
                quote = ch
            if ch == ";":
                s = "".join(buf).strip()
                if s:
                    out.append(s)
                buf = []
                continue
            buf.append(ch)
        s = "".join(buf).strip()
        if s:
            out.append(s)
        return out

    n = 0
    seen: set[str] = set()
    overwrites: list[tuple[str, str, str]] = []
    for sql in sorted((PROJ / "04-silver-jobs").glob("*.sql")):
        key, job = sql.stem.split("__", 1)
        text = sql.read_text(encoding="utf-8")
        for st in stmts(text):
            m = TGT.match(st)
            if not m:
                continue
            target = m.group(1).lower()
            tbl = target.split(".")[-1]
            if not tbl.startswith("silver_job_"):
                # silver 作业回写 bronze：单独登记，不在 03 里生成 DDL（见 00-OVERWRITES-BRONZE.md）
                overwrites.append((key, job, target))
                continue
            if tbl in seen:
                continue
            seen.add(tbl)
            cols = select_aliases(st) or select_aliases(
                "CREATE OR REPLACE TABLE x USING DELTA AS\n" + st)
            if not cols:
                continue
            lines, todo = [], 0
            for c in cols:
                if not c:
                    lines.append("  _col_unknown STRING COMMENT 'TODO 表达式无别名'")
                    todo += 1
                    continue
                cand = idx.get(c)
                typ = cand.most_common(1)[0][0] if cand else "STRING"
                if not cand:
                    todo += 1
                lines.append(f"  `{c}` {typ} COMMENT '{'TODO 类型待确认' if not cand else ''}'")
            body_txt = [
                "-- ---------------------------------------------------------------------------",
                f"-- key      : {key}",
                f"-- job      : {job}",
                "-- layer    : silver",
                f"-- target   : {target}",
                f"-- columns  : {len(cols)}  (由该条 SQL 的输出别名解析)",
                f"-- inferred : {len(cols) - todo}/{len(cols)} 列类型可从源表推出，其余标 TODO",
                "-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，",
                "--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。",
                "-- ---------------------------------------------------------------------------",
                f"CREATE TABLE IF NOT EXISTS {target} (",
                ",\n".join(lines),
                "",
                ") USING DELTA",
                "TBLPROPERTIES ('delta.columnMapping.mode' = 'name');",
                "",
            ]
            (base / f"{tbl}.sql").write_text("\n".join(body_txt), encoding="utf-8")
            n += 1

    # ---------- 参考表：不由调度产出，建表 + 一次性 seed ----------
    ref_p = MSF / "contracts/reference-tables.json"
    if ref_p.exists():
        ref = json.loads(ref_p.read_text(encoding="utf-8"))
        seed_lines = [
            "-- ---------------------------------------------------------------------------",
            "-- 参考表 seed（一次性执行；不参与每日调度）",
            "--",
            "-- 这些表在 DataWorks 里由 copy_data_script_prd.sql 从另一个项目 rws_ods_prd 拷入，",
            "-- 不是 ETL 产出、也不是 MySQL 直采。rws_ods_prd 不在本次迁移范围。",
            "-- 上线前必须由业务方从源项目导出数据再灌进来，否则读它的作业拿到空结果。",
            "-- ---------------------------------------------------------------------------",
            "",
        ]
        for t in ref["tables"]:
            cols = []
            for col in t["columns"]:
                c, ty = col[0], col[1]
                cm = col[2] if len(col) > 2 else ""
                cols.append(f"  `{c}` {ty}" + (f" COMMENT '{cm}'" if cm else ""))
            body = [
                "-- ---------------------------------------------------------------------------",
                "-- layer    : silver (reference)",
                f"-- target   : parms.{t['table']}",
                f"-- readers  : {', '.join(t['readers'])}",
                f"-- source   : {t['source']}",
                f"-- seed     : {t['seed']}",
                "-- ---------------------------------------------------------------------------",
                f"CREATE TABLE IF NOT EXISTS parms.{t['table']} (",
                ",\n".join(cols),
                "",
                ") USING DELTA",
                "TBLPROPERTIES ('delta.columnMapping.mode' = 'name');",
                "",
            ]
            (base / f"{t['table']}.sql").write_text("\n".join(body), encoding="utf-8")
            n += 1
            seed_lines.append(f"-- {t['table']}: {t['seed']}")
            seed_lines.append(f"--   INSERT INTO parms.{t['table']} SELECT * FROM <导出文件>;")
            seed_lines.append("")
        (base / "00-seed-reference.sql").write_text("\n".join(seed_lines), encoding="utf-8")

    if overwrites:
        lines = ["# silver 作业回写 bronze —— 必须决策的架构冲突", "",
                 "这些语句在原来 DataWorks 里是「入湖后原地加工」：DataX 同步 → merge 作业改写同一张表 → 下游读改好的表。",
                 "迁移到 Fabric 后它们会**覆盖 bronze**，破坏三件事：",
                 "",
                 "1. bronze 不再是 MySQL 的纯镜像（规范 R-3.1）；",
                 "2. `CREATE OR REPLACE ... AS SELECT` 会丢掉 `_ingested_at` / `_batch_id`，",
                 "   下一轮增量 MERGE 的 `UPDATE SET *` 因列集不一致而失败（**第 1 天正常，第 2 天挂**）；",
                 "3. 行数漂移审计会把正常增量误报成删除。",
                 "",
                 "## 受影响的语句", "",
                 "| key | 作业 | 被覆盖的 bronze 表 |", "|---|---|---|"]
        lines += [f"| {k} | `{j}` | `{t}` |" for k, j, t in overwrites]
        lines += ["", "## 三个选项", "",
                  "| 方案 | 做法 | 代价 |", "|---|---|---|",
                  "| A 保持现状 | 接受 bronze 可被加工，作业里补回 `_ingested_at`/`_batch_id` 透传 | 改 6 条语句；层纯度丢失 |",
                  "| B 拆到 silver | 这 6 张表产出 `silver_job_*_curated`，下游 163 处引用改名 | 改名机械但影响面大 |",
                  "| C 延迟到 silver 之后 | bronze 只进不出，加工逻辑并入下游 silver 作业 | 合并逻辑，工作量最大 |",
                  "", "**建议 B**：bronze 保持纯镜像，增量水位才站得住；163 处引用可由 mapping 统一改名，不需手改。"]
        (base / "00-OVERWRITES-BRONZE.md").write_text("\n".join(lines) + "\n", encoding="utf-8")

    return n


# ------------------------------------------------------------------ 05 / 07

def gen_report_ddl() -> tuple[int, int]:
    all_ddl: list[tuple[str, str, str, str]] = []
    contract = json.loads((MSF / "contracts/report-contract.json").read_text(encoding="utf-8"))
    tables = contract["tables"]
    gold_dir = PROJ / "05-gold-ddl"
    exp_dir = PROJ / "07-export-ddl"
    for d in (gold_dir, exp_dir):
        for f in d.glob("*"):
            if f.is_file() and f.name != ".gitkeep":
                f.unlink()

    gold_n = exp_n = 0
    _mp = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    exp_jobs = {x["job"] for x in _mp if x["layer"] == "export"}
    for r in csv.DictReader((CONTRACTS / "export-tables.csv").open(encoding="utf-8-sig")):
        if r["job"] not in exp_jobs:
            continue
        tgt = r["target_table"]
        cols = tables.get(tgt)
        if not cols:
            print(f"  ! 契约缺表 {tgt}")
            continue
        gold_tbl = f"parms.gold_report_{r['target_db']}_{tgt}"
        mp_all = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
        gold_key = next((x["key"] for x in mp_all if x["layer"] == "gold"
                         and x["lakehouse_table"] == gold_tbl.replace("parms.", "")), "")
        exp_key = next((x["key"] for x in mp_all if x["layer"] == "export" and x["job"] == r["job"]), "")
        gold_job_name = next((x["job"] for x in mp_all if x["layer"] == "gold" and x["key"] == gold_key), "")
        key = gold_key

        # --- gold (Delta) ---
        g = ["-- ---------------------------------------------------------------------------",
             f"-- key      : {gold_key}",
             f"-- job      : {gold_job_name}",
             "-- layer    : gold",
             f"-- target   : {gold_tbl}",
             f"-- source   : MySQL 契约 {r['target_db']}.{tgt}  ({len(cols)} 列)",
             f"-- consumed by: {r['job']}（出湖作业，见 08-export-jobs）",
             "-- note     : 列名列序与 MySQL 契约逐字一致；无 PK / 无自增（Delta 不强制）",
             "-- ---------------------------------------------------------------------------",
             f"CREATE TABLE IF NOT EXISTS {gold_tbl} ("]
        gcols = []
        for row in cols:
            name, _ord, typ, nullable, _dflt, _key, _extra = row[:7]
            gcols.append(f"  `{name.lower()}` {spark_type(typ)} COMMENT '契约类型 {typ}'")
        g += [",\n".join(gcols)]
        g += [") USING DELTA",
              f"COMMENT '{r['job']} -> {r['target_db']}.{tgt}_mf'",
              "TBLPROPERTIES ('delta.columnMapping.mode' = 'name');", ""]
        (gold_dir / f"{key}__{r['job']}.sql").write_text("\n".join(g), encoding="utf-8")
        gold_n += 1

        # --- export (MySQL _mf) ---
        e = ["-- ---------------------------------------------------------------------------",
             f"-- key      : {exp_key}",
             f"-- job      : {r['job']}",
             "-- layer    : export",
             f"-- target   : {r['target_db']}.{tgt}_mf",
             f"-- source   : 湖内 {gold_tbl}",
             f"-- columns  : {len(cols)}  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)",
             "-- ---------------------------------------------------------------------------",
             f"CREATE TABLE IF NOT EXISTS `{r['target_db']}`.`{tgt}_mf` ("]
        pk = [row[0] for row in cols if str(row[5]).upper() == "PRI"]
        body = []
        for row in cols:
            name, _ord, typ, nullable, dflt, _key, extra = row[:7]
            piece = f"  `{name}` {typ}"
            if str(nullable).upper() == "NO":
                piece += " NOT NULL"
            if dflt is not None and str(dflt) != "":
                piece += f" DEFAULT {dflt}"
            if "auto_increment" in str(extra).lower():
                piece += " AUTO_INCREMENT"
            piece += f" COMMENT 'gold {gold_tbl.split('.')[-1]}.{name.lower()}'"
            body.append(piece)
        if pk:
            body.append(f"  PRIMARY KEY ({', '.join('`' + p + '`' for p in pk)})")
        e += [",\n".join(body)]
        e += [f") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='{r['job']} 出湖表（_mf）';", ""]
        (exp_dir / f"{exp_key}__{r['job']}.sql").write_text("\n".join(e), encoding="utf-8")
        all_ddl.append((exp_key, r["target_db"], f"{tgt}_mf", "\n".join(e)))
        exp_n += 1
    if all_ddl:
        head = [
            "-- ===========================================================================",
            "-- 出湖表建表脚本（全部一次性执行）",
            "-- 目标库：" + "、".join(sorted({d for _k, d, _t, _s in all_ddl})),
            f"-- 表数  ：{len(all_ddl)}",
            "-- 说明  ：表名 = 报表表名 + _mf；列类型取自契约，不照抄 UAT DDL。",
            "-- 幂等  ：IF NOT EXISTS，重复执行安全。",
            "-- ===========================================================================",
            "",
            "SET NAMES utf8mb4;",
            "",
        ]
        for key, db, tb, sql in all_ddl:
            head.append(f"-- {key}  {db}.{tb}")
            head.append(sql)
            head.append("")
        head.append("-- 校验：应返回 " + str(len(all_ddl)) + " 行")
        head.append(
            "SELECT table_name FROM information_schema.tables\n"
            "WHERE table_schema = '" + sorted({d for _k, d, _t, _s in all_ddl})[0] + "'\n"
            "  AND table_name LIKE '%\\_mf'\nORDER BY table_name;")
        (exp_dir / "00-CREATE-ALL-MF.sql").write_text("\n".join(head) + "\n", encoding="utf-8")

    return gold_n, exp_n


# ------------------------------------------------------------------ 08 export

EXPORT_PY = '''# ---------------------------------------------------------------------------
# key      : @@KEY@@
# job      : @@JOB@@
# layer    : export
# variant  : legacy
# source   : @@GOLD@@
# target   : @@DB@@.@@TABLE@@_mf
# columns  : @@NCOL@@  (按契约列序写入，不按名匹配)
# ---------------------------------------------------------------------------
# 由 tools/gen_report_layer.py 生成，请勿手改。
# 语义等价 DataX 的 truncate + insert：SaveMode.Overwrite + truncate=true
# （Spark 的 truncate 选项只在 overwrite 下生效，append 不会清表）。
# ---------------------------------------------------------------------------

# Parameters  (Fabric pipeline 通过 baseParameters 覆盖)
ENV         = "sit"
MAPPING_KEY = "@@KEY@@"     # 到 framework.t_export_mapping 查源湖表 / 目标库表

import datetime as dt

# --- 出湖映射：源湖表、目标库、目标表 全部来自配置表，代码里不写死 --------
_m = (spark.sql(f"""
    SELECT source_schema, source_table, target_db, target_table
    FROM framework.t_export_mapping
    WHERE env = '{ENV}' AND mapping_key = '{MAPPING_KEY}' AND is_enabled
""").first())
if _m is None:
    raise RuntimeError(
        f"framework.t_export_mapping 缺少 env={ENV} mapping_key={MAPPING_KEY} 的配置")

SOURCE_SCHEMA, SOURCE_TABLE, TARGET_DB, TARGET_TABLE = _m
SOURCE = f"{SOURCE_SCHEMA}.{SOURCE_TABLE}"

_row = (spark.sql(f"""
    SELECT host, port, user_name, key_vault, secret_name, jdbc_options
    FROM framework.t_connection
    WHERE env = '{ENV}' AND logical_db = 'report' AND is_enabled
""").first())
if _row is None:
    raise RuntimeError(f"framework.t_connection 缺少 env={ENV} logical_db=report 的配置")

HOST, PORT, DB_USER, KEY_VAULT, SECRET, OPTS = _row
JDBC_URL = f"jdbc:mysql://{HOST}:{PORT}/{TARGET_DB}?{OPTS or ''}"
DB_PWD = mssparkutils.credentials.getSecret(KEY_VAULT, SECRET)

# --- 1 读 gold ---
df = spark.table(SOURCE)
_cols = @@COL_LIST@@
_missing = [c for c in _cols if c not in df.columns]
if _missing:
    raise RuntimeError(f"gold 表缺列: {_missing}")
# 按契约列序（位置写入），并显式 cast 到目标类型
df = df.select(*[F.col(f"`{c}`").cast(t) for c, t in @@COLTYPE@@])

_src_rows = df.count()
print(f"{SOURCE} -> {TARGET_DB}.{TARGET_TABLE}  行数 {_src_rows}")

# --- 2 truncate + insert ---
(df.write.format("jdbc")
   .option("url", JDBC_URL)
   .option("dbtable", f"`{TARGET_TABLE}`")
   .option("user", DB_USER).option("password", DB_PWD)
   .option("driver", "com.mysql.cj.jdbc.Driver")
   .option("truncate", "true")
   .option("batchsize", "5000")
   .option("isolationLevel", "READ_COMMITTED")
   .mode("overwrite")
   .save())

# --- 3 行数校验（不一致立即失败，不进入下一张）---
_chk = (spark.read.format("jdbc")
        .option("url", JDBC_URL).option("dbtable", f"(SELECT COUNT(*) AS c FROM `{TARGET_TABLE}`) q")
        .option("user", DB_USER).option("password", DB_PWD).load()).first()["c"]
if _chk != _src_rows:
    raise RuntimeError(f"行数校验失败: gold={_src_rows} mysql={_chk}")
print(f"OK {TARGET_DB}.{TARGET_TABLE} = {_chk} 行")
@@POSTSQL@@
'''


def gen_export_jobs() -> int:
    base = PROJ / "08-export-jobs"
    for f in base.glob("*"):
        if f.is_file() and f.name != ".gitkeep":
            f.unlink()
    contract = json.loads((MSF / "contracts/report-contract.json").read_text(encoding="utf-8"))
    tables = contract["tables"]
    mp = [r for r in csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig"))
          if r["layer"] == "gold"]

    n = 0
    exp_jobs2 = {x["job"] for x in csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")) if x["layer"] == "export"}
    for r in csv.DictReader((CONTRACTS / "export-tables.csv").open(encoding="utf-8-sig")):
        if r["job"] not in exp_jobs2:
            continue
        cols = tables.get(r["target_table"])
        if not cols:
            continue
        gold_tbl = f"parms.gold_report_{r['target_db']}_{r['target_table']}"
        mp_exp = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
        key = next((x["key"] for x in mp_exp
                    if x["layer"] == "export" and x["job"] == r["job"]), "")
        names = [row[0].lower() for row in cols]
        types = [row[2] for row in cols]
        coltype = "[" + ", ".join(f'("{c}", "{spark_type(t)}")' for c, t in zip(names, types)) + "]"

        post = (r.get("post_sql") or "").replace("${bizdate}", "{BIZDATE}")
        if post.strip():
            post_code = (f"# --- 4 postSql（写完成标志）。目标表加 _mf，且必须在本表写入成功之后 ---\n"
                         f"_bizdate = spark.conf.get('bizdate', __import__('datetime').datetime.now().strftime('%Y%m%d'))\n"
               f"_post = \"\"\"{post.strip()}\"\"\".replace('{{BIZDATE}}', _bizdate).replace('report_common_config', "
                         f"'report_common_config_mf')\n"
                         f"_conn = spark._jvm.java.sql.DriverManager  # noqa: F841  (占位，实际用 JDBC 执行)\n"
                         f"print('postSql 待执行:', _post[:120])\n")
        else:
            post_code = ""

        code = (EXPORT_PY
                .replace("@@KEY@@", key)
                .replace("@@JOB@@", r["job"])
                .replace("@@GOLD@@", gold_tbl)
                .replace("@@DB@@", r["target_db"])
                .replace("@@TABLE@@", r["target_table"])
                .replace("@@NCOL@@", str(len(names)))
                .replace("@@COL_LIST@@", "[" + ", ".join(f'"{c}"' for c in names) + "]")
                .replace("@@COLTYPE@@", coltype)
                .replace("@@POSTSQL@@", post_code))
        # F is used but not imported in the template header
        code = code.replace("import datetime as dt",
                            "import datetime as dt\nfrom pyspark.sql import functions as F")
        stem = f"{key}__{r['job']}"
        (base / f"{stem}.py").write_text(code, encoding="utf-8")

        md = (f"# {key} · {r['job']}\n\n| 项 | 值 |\n|---|---|\n"
              f"| 源 | `{gold_tbl}` |\n| 目标 | `{r['target_db']}.{r['target_table']}_mf` |\n"
              f"| 列数 | {len(names)} |\n")
        nb = {"cells": [{"cell_type": "markdown", "metadata": {}, "source": md.splitlines(keepends=True)},
                        {"cell_type": "code", "metadata": {}, "source": code.splitlines(keepends=True),
                         "outputs": [], "execution_count": None}],
              "metadata": {"kernelspec": {"display_name": "Synapse PySpark", "name": "synapse_pyspark",
                                          "language": "Python"},
                           "language_info": {"name": "python"},
                           "dependencies": {"lakehouse": {"default_lakehouse_name": "",
                                                          "default_lakehouse_workspace_id": ""}}},
              "nbformat": 4, "nbformat_minor": 5}
        (base / f"{stem}.ipynb").write_text(json.dumps(nb, ensure_ascii=False, indent=1), encoding="utf-8")
        n += 1
    return n


def gen_export_mapping_seed() -> int:
    """framework.t_export_mapping 的种子：每张出湖表一行。"""
    mp = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    exp = [r for r in mp if r["layer"] == "export"]
    if not exp:
        return 0
    lines = [
        "-- 出湖映射种子：mapping_key -> 湖内源表 / MySQL 目标库表。",
        "-- 作业里只有 MAPPING_KEY；换库换表只改这里。",
        "-- 幂等：先删后插。",
        "",
        "DELETE FROM framework.t_export_mapping;",
        "",
    ]
    for r in exp:
        sch, tbl = "parms", r["lakehouse_table"]
        lines.append(
            "INSERT INTO framework.t_export_mapping VALUES ("
            f"'sit', '{r['key']}', '{sch}', '{tbl}', "
            f"'{r['target_mysql_db']}', '{r['target_mysql_table']}', NULL, true);")
    (PROJ / "07-export-ddl" / "00-seed-export-mapping.sql").write_text(
        "\n".join(lines) + "\n", encoding="utf-8")
    return len(exp)


def main() -> None:
    for _d in ("03-silver-ddl", "05-gold-ddl", "07-export-ddl", "08-export-jobs"):
        (PROJ / _d).mkdir(parents=True, exist_ok=True)
    idx = type_index()
    n_sil = gen_silver_ddl(idx)
    n_gold, n_exp = gen_report_ddl()
    n_job = gen_export_jobs()
    n_map = gen_export_mapping_seed()
    print(f"03-silver-ddl : {n_sil}")
    print(f"05-gold-ddl   : {n_gold}")
    print(f"07-export-ddl : {n_exp}")
    print(f"08-export-jobs: {n_job}")
    print(f"export 映射种子 : {n_map}")


if __name__ == "__main__":
    main()