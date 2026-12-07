"""Generate 01-bronze-ddl for both product projects.

Input
  contracts/mapping.csv                bronze rows per variant
  refernces/业务库脚本/**/*-schema-*.sql  MySQL DDL (columns / types / comments)

Output
  <project>/01-bronze-ddl/00-create-schema.sql
  <project>/01-bronze-ddl/<schema>/<KEY>__<job>.sql
  <project>/01-bronze-ddl/00-index.md

Rules honoured
  R-1.2  bronze 名 = <schema>.bronze_raw_<mysql_db>_<mysql_table>
  R-3.4  framework columns _ingested_at / _batch_id appended
  §3.1   column names lowercased, source order preserved
"""
from __future__ import annotations

import csv
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

HERE = Path(__file__).resolve()
MSF = HERE.parents[1]
ROOT = HERE.parents[2]
CONTRACTS = MSF / "contracts"
REF = MSF / "refernces" / "业务库脚本"

PROJECTS = {"legacy": ROOT / "old", "new": ROOT / "new"}



def pysq(s: str) -> str:
    """Escape single quotes for a SQL string literal."""
    return (s or "").replace("'", "''")

CREATE = re.compile(r"CREATE TABLE `(?P<db>[^`]+)`\.`(?P<tb>[^`]+)` \((?P<body>.*?)\) ENGINE", re.S)
COL = re.compile(r"`(?P<name>[^`]+)`\s+(?P<type>[A-Za-z]+(?:\([^)]*\))?)(?P<rest>.*)", re.S)
SKIP = ("PRIMARY KEY", "UNIQUE ", "KEY ", "INDEX ", "CONSTRAINT ", "FULLTEXT ", "FOREIGN KEY")

# MySQL -> Spark/Delta. Fidelity first: no silent broadening that would hide a narrowing.
TYPE_MAP = {
    "bigint": "BIGINT", "int": "INT", "integer": "INT", "mediumint": "INT",
    "smallint": "SMALLINT", "tinyint": "BYTE",
    "decimal": "DECIMAL", "numeric": "DECIMAL",
    "float": "FLOAT", "double": "DOUBLE", "real": "DOUBLE", "bit": "BIGINT",
    "char": "STRING", "varchar": "STRING", "tinytext": "STRING", "text": "STRING",
    "mediumtext": "STRING", "longtext": "STRING", "enum": "STRING", "set": "STRING",
    "json": "STRING", "time": "STRING", "year": "INT",
    "date": "DATE", "datetime": "TIMESTAMP", "timestamp": "TIMESTAMP",
    "binary": "BINARY", "varbinary": "BINARY", "blob": "BINARY",
    "tinyblob": "BINARY", "mediumblob": "BINARY", "longblob": "BINARY",
}
FRAMEWORK_COLS = [
    ("_ingested_at", "TIMESTAMP", "框架列：本轮入湖时间"),
    ("_batch_id", "STRING", "框架列：本轮批次号（pipeline run id）"),
]


def spark_type(mysql_type: str) -> str:
    base = mysql_type.lower().split("(")[0].strip()
    mapped = TYPE_MAP.get(base, "STRING")
    m = re.search(r"\(([\d,\s]+)\)", mysql_type)
    if mapped == "DECIMAL" and m:
        inner = m.group(1).replace(" ", "")
        if "," in inner:
            p, s = inner.split(",")[:2]
            return f"DECIMAL({p},{s})"
        return f"DECIMAL({inner},0)"
    return mapped


def parse_ref() -> dict[tuple[str, str], list[dict]]:
    out: dict[tuple[str, str], list[dict]] = {}
    for system in ("PAMS", "BME"):
        for f in (REF / system).glob("*-schema-*.sql"):
            text = f.read_text(encoding="utf-8", errors="replace")
            for m in CREATE.finditer(text):
                cols: list[dict] = []
                for chunk in re.split(r"(?<=\)),(?=`)|,(?=`)", m.group("body")):
                    chunk = chunk.strip()
                    if not chunk or chunk.upper().startswith(SKIP):
                        continue
                    cm = COL.match(chunk)
                    if not cm:
                        continue
                    rest = cm.group("rest")
                    comment = ""
                    cc = re.search(r"COMMENT\s+'((?:[^'\\]|\\.)*)'", rest, re.I)
                    if cc:
                        comment = cc.group(1).replace("\\'", "'")
                    nullable = "NOT NULL" not in rest.upper()
                    cols.append({
                        "name": cm.group("name").lower(),
                        "mysql_type": cm.group("type").lower(),
                        "spark_type": spark_type(cm.group("type")),
                        "nullable": nullable,
                        "comment": comment,
                    })
                pk = re.findall(r"PRIMARY KEY\(([^)]*)\)", m.group("body"))
                pk_cols = [c.strip().strip("`").lower() for c in pk[0].split(",")] if pk else []
                for c in cols:
                    c["is_pk"] = c["name"] in pk_cols
                out[(m.group("db"), m.group("tb"))] = cols
    return out


def esc(s: str) -> str:
    return s.replace("\\", "\\\\").replace("'", "\\'")


def render(ddl: dict, schema: str, table: str, mysql_db: str, mysql_table: str,
           key: str, job: str, strategy: str, variant: str, logical_db: str) -> str:
    n = len(ddl) + len(FRAMEWORK_COLS)
    head = [
        "-- ---------------------------------------------------------------------------",
        f"-- key      : {key}",
        f"-- job      : {job}",
        "-- layer    : bronze",
        f"-- variant  : {variant}",
        f"-- target   : {schema}.{table}",
        f"-- source   : logical_db={logical_db}  mysql_table={mysql_table}",
        f"-- source(uat): {mysql_db}.{mysql_table}",
        f"-- strategy : {strategy}",
        f"-- columns  : {n}  ({len(ddl)} 源列 + 2 框架列)",
        "-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制",
        ("-- note     : 无主键，禁止 MERGE；只能全量覆盖（CREATE OR REPLACE）或 append"
         if strategy == "FULL_ONLY_NO_PK" else
         f"-- note     : 增量策略 {strategy}，按主键 MERGE"),
        "-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析",
        "-- ---------------------------------------------------------------------------",
    ]
    lines: list[str] = []
    for c in ddl:
        tag = []
        if c["is_pk"]:
            tag.append("PK")
        if not c["nullable"]:
            tag.append("NOT NULL")
        comment = c["comment"]
        if tag:
            comment = f"[{'/'.join(tag)}] {comment}".strip()
        piece = f"  `{c['name']}` {c['spark_type']}"
        if comment:
            piece += f" COMMENT '{esc(comment[:200])}'"
        lines.append(piece)
    for name, typ, cmt in FRAMEWORK_COLS:
        lines.append(f"  `{name}` {typ} COMMENT '{cmt}'")

    pk_cols = [c["name"] for c in ddl if c["is_pk"]]
    body = ",\n".join(lines)
    tail = [
        ")",
        "USING DELTA",
        f"COMMENT 'bronze 源表镜像 logical={logical_db}.{mysql_table}（variant={variant}）'",
        "TBLPROPERTIES (",
        "  'delta.columnMapping.mode' = 'name',",
        "  'delta.enableChangeDataFeed' = 'false',",
        "  'delta.autoOptimize.optimizeWrite' = 'true'",
        ");",
    ]
    out = head + [f"CREATE TABLE IF NOT EXISTS {schema}.{table} ("] + [body] + tail + [""]
    if pk_cols:
        out.append(f"-- MERGE key (PK): {', '.join(pk_cols)}")
    else:
        out.append("-- MERGE key: 无主键 → 只能全量 overwrite，禁止 MERGE")
    out.append(f"-- 增量策略: {strategy}")
    return "\n".join(out) + "\n"


def main() -> None:
    _tp = ROOT / "toolkit/contracts/ingest-transforms.json"
    _TRANSFORMS = json.loads(_tp.read_text(encoding="utf-8")) if _tp.exists() else {}
    mapping = list(csv.DictReader((CONTRACTS / "mapping.csv").open(encoding="utf-8-sig")))
    ref = parse_ref()

    # 新工程（SAP 版 dwma）用自己目录下的 mapping
    new_map = ROOT / "new/10-mapping/mapping.csv"
    if new_map.exists():
        mapping += list(csv.DictReader(new_map.open(encoding="utf-8-sig")))

    for variant, project in PROJECTS.items():
        rows = [r for r in mapping if r["variant"] == variant and r["layer"] == "bronze"]
        base = project / "01-bronze-ddl"
        base.mkdir(parents=True, exist_ok=True)
        for stale in base.rglob("*.sql"):
            stale.unlink()

        schemas = sorted({r["lakehouse_schema"] for r in rows})
        manifest = [
            "-- 建 lakehouse schema（Fabric 中每个 schema 对应 lakehouse 的 Tables/<schema>）",
            "-- 幂等，可重复执行",
            "",
        ]
        manifest += [f"CREATE SCHEMA IF NOT EXISTS {s};" for s in schemas]
        manifest += [
            "",
            "CREATE SCHEMA IF NOT EXISTS framework;  -- 控制表 / 审计表",
            "",
            "-- 框架表：入湖水位与 schema 漂移审计",
            "CREATE TABLE IF NOT EXISTS framework.control_t_ingestion_state (",
            "  lakehouse_schema STRING NOT NULL COMMENT 'parms / bme',",
            "  table_name       STRING NOT NULL COMMENT 'bronze 表名',",
            "  variant          STRING NOT NULL COMMENT 'legacy / sap',",
            "  watermark_column STRING COMMENT '水位列',",
            "  last_watermark   TIMESTAMP COMMENT '已成功落湖的最后水位',",
            "  last_run_at      TIMESTAMP COMMENT '本轮开始时间',",
            "  last_status      STRING COMMENT 'SUCCESS / FAILED'",
            ") USING DELTA",
            "TBLPROPERTIES ('delta.columnMapping.mode' = 'name');",
            "",
            "CREATE TABLE IF NOT EXISTS framework.audit_bronze_schema_drift (",
            "  run_at           TIMESTAMP NOT NULL,",
            "  lakehouse_schema STRING NOT NULL,",
            "  table_name       STRING NOT NULL,",
            "  variant          STRING NOT NULL,",
            "  snapshot_cols    INT COMMENT '建表快照列数',",
            "  actual_cols      INT COMMENT '本轮实际列数',",
            "  added_cols       STRING COMMENT '本轮新增列，逗号分隔',",
            "  dropped_cols     STRING COMMENT '本轮消失列，逗号分隔'",
            ") USING DELTA",
            "TBLPROPERTIES ('delta.columnMapping.mode' = 'name');",
            "",
            "-- 连接表：逻辑库 → 各环境物理库。作业只认 logical_db，环境差异全部收敛在这里。",
            "-- 换库（如 trans 从 rwsdb_uat_trans 搬到 transactiondb_new）只改这张表，不改脚本。",
            "CREATE TABLE IF NOT EXISTS framework.t_connection (",
            "  env          STRING NOT NULL COMMENT 'sit / uat / prd',",
            "  logical_db   STRING NOT NULL COMMENT 'agent / user / payment / product / transaction',",
            "  physical_db  STRING NOT NULL COMMENT '实际 MySQL 库名',",
            "  host         STRING NOT NULL,",
            "  port         INT    NOT NULL,",
            "  user_name    STRING NOT NULL,",
            "  key_vault    STRING NOT NULL COMMENT '存放密码的 Key Vault 名（按环境不同）',",
            "  secret_name  STRING NOT NULL COMMENT 'Key Vault 里的密码 secret 名',",
            "  jdbc_options STRING COMMENT '额外 JDBC 参数，如 useSSL=false',",
            "  is_enabled   BOOLEAN NOT NULL",
            ") USING DELTA",
            "TBLPROPERTIES ('delta.columnMapping.mode' = 'name');",
            "",
            "-- 周对账审计：每次 RECONCILE 写一行，漂移可追溯（R-5.8/R-5.9）",
            "CREATE TABLE IF NOT EXISTS framework.audit_bronze_reconcile (",
            "  env              STRING NOT NULL,",
            "  lakehouse_schema STRING NOT NULL,",
            "  table_name       STRING NOT NULL,",
            "  variant          STRING NOT NULL,",
            "  src_rows         BIGINT,",
            "  tgt_rows         BIGINT,",
            "  delta            BIGINT,",
            "  status           STRING COMMENT 'OK / LAKE_MORE / LAKE_LESS',",
            "  run_at           TIMESTAMP",
            ") USING DELTA",
            "TBLPROPERTIES ('delta.columnMapping.mode' = 'name');",
            "",
            "-- 表映射：哪张表在哪个库、落到湖内哪个 schema/表。作业只认 mapping_key。",
            "-- 「某些表在库1、某些表在库2」只改这张表的 logical_db，不改生成物。",
            "CREATE TABLE IF NOT EXISTS framework.t_table_mapping (",
            "  env            STRING NOT NULL COMMENT 'sit / uat / prd',",
            "  mapping_key    STRING NOT NULL COMMENT '作业键，如 B001',",
            "  logical_db     STRING NOT NULL COMMENT '源库逻辑名，连 t_connection',",
            "  source_table   STRING NOT NULL COMMENT '源 MySQL 表名',",
            "  target_schema  STRING NOT NULL COMMENT '湖内 schema',",
            "  target_table   STRING NOT NULL COMMENT '湖内表名',",
            "  watermark_col  STRING COMMENT '增量水位列，空=无',",
            "  primary_keys   STRING COMMENT '逗号分隔主键，空=无主键',",
            "  strategy       STRING NOT NULL COMMENT 'watermark_merge / full_overwrite / ...',",
            "  src_filter     STRING COMMENT '入湖过滤条件，空=不过滤',",
            "  num_partitions INT COMMENT '并行读分区数',",
            "  reconcile      BOOLEAN NOT NULL COMMENT '是否做行数比对',",
            "  is_enabled     BOOLEAN NOT NULL",
            ") USING DELTA",
            "TBLPROPERTIES ('delta.columnMapping.mode' = 'name');",
            "",
            "-- 出湖映射：湖内哪张表写到 MySQL 哪个库的哪张表。作业只认 mapping_key。",
            "CREATE TABLE IF NOT EXISTS framework.t_export_mapping (",
            "  env            STRING NOT NULL COMMENT '环境',",
            "  mapping_key    STRING NOT NULL COMMENT '作业键，如 G001',",
            "  source_schema  STRING NOT NULL COMMENT '湖内 schema',",
            "  source_table   STRING NOT NULL COMMENT '湖内表（gold_report_*）',",
            "  target_db      STRING NOT NULL COMMENT 'MySQL 库名，SIT 为 bmereport',",
            "  target_table   STRING NOT NULL COMMENT 'MySQL 表名，报表表名 + _mf',",
            "  column_count   INT COMMENT '契约列数，写入时校验',",
            "  is_enabled     BOOLEAN NOT NULL",
            ") USING DELTA",
            "TBLPROPERTIES ('delta.columnMapping.mode' = 'name');",
            "",
        ]
        (base / "00-create-schema.sql").write_text("\n".join(manifest), encoding="utf-8")

        # --- seed: logical -> physical per env ---
        # SIT 的物理库名与 UAT 完全不同，host 也不是一个库一台：
        #   PAMS 库（agent/user）     -> 10.243.110.87
        #   BME  库（payment/product/transaction/report + 依赖） -> 10.248.194.55
        # 密码不进表，只记 Key Vault 的 secret 名。
        SIT_PHYS = {
            "agent": "rwsdb_sit_agent",
            "user": "rwsdb_sit_user",
            "payment": "bmepaymentsit",
            "product": "bme-product-migration-test",
            "transaction": "bme-transaction-migration-test",
            "report": "bmereport",
        }
        SIT_HOST_PAMS = "10.243.110.87"
        SIT_HOST_BME = "10.248.194.55"
        PAMS_DBS = {"agent", "user"}

        logical_phys: dict[str, str] = {}
        for r in rows:
            logical_phys.setdefault(r["logical_db"], r["mysql_db"])

        seed = [
            "-- 连接表种子数据：只填 logical_db → physical_db / host 的对应关系。",
            "-- 密码不在表里，只记 Key Vault 的 secret 名（作业运行期 getSecret 取）。",
            "-- 幂等：先删后插，重复执行安全。",
            "",
            "DELETE FROM framework.t_connection;",
            "",
        ]
        for env in ("sit",):
            for lg, phys in sorted(logical_phys.items()):
                if env == "sit":
                    phys_env = SIT_PHYS.get(lg, phys)
                    host = SIT_HOST_PAMS if lg in PAMS_DBS else SIT_HOST_BME
                    user = "mysqladmin"      # SIT 共用 DBA 账号；生产请换成只读专用账号
                else:
                    phys_env = (phys.replace("rwsdb_uat_", f"rwsdb_{env}_")
                                if phys.startswith("rwsdb_uat_") else phys)
                    host = f"TODO-{env}-mysql-host"
                    user = f"pams_{env}"
                seed.append(
                    "INSERT INTO framework.t_connection VALUES "
                    f"('{env}', '{lg}', '{phys_env}', '{host}', 3306, "
                    f"'{user}', 'kv-pams-{env}', 'kv-mysql-{env}-{lg}', "
                    f"'useSSL=true&serverTimezone=Asia/Singapore', true);")
        (base / "01-seed-connection.sql").write_text("\n".join(seed) + "\n", encoding="utf-8")

        # --- seed: 表映射（每张入湖表一行，按环境各一份）---
        map_seed = [
            "-- 表映射种子：mapping_key -> 源库 / 源表 / 湖内 schema / 湖内表。",
            "-- 作业里只有 MAPPING_KEY，没有表名；换库换表只改这里。",
            "-- 幂等：先删后插。",
            "",
            "DELETE FROM framework.t_table_mapping;",
            "",
        ]
        for env in ("sit",):
            for r in rows:
                pk = ",".join(k.strip().lower() for k in re.split(r"[,|]", r["primary_keys"] or "") if k.strip())
                sf = (_TRANSFORMS.get(r["key"], {}) or {}).get("filter") or ""
                npart = 8 if r["primary_keys"] else 1
                rec = "true" if r["incremental_strategy"] != "FULL_ONLY_NO_PK" else "false"
                map_seed.append(
                    "INSERT INTO framework.t_table_mapping VALUES ("
                    f"'{env}', '{r['key']}', '{r['logical_db']}', '{r['mysql_table']}', "
                    f"'{r['lakehouse_schema']}', '{r['lakehouse_table']}', "
                    f"'{pysq(r['watermark_column'] or '')}', '{pysq(pk)}', "
                    f"'{r['incremental_strategy']}', '{pysq(sf)}', {npart}, {rec}, true);")
        (base / "02-seed-table-mapping.sql").write_text("\n".join(map_seed) + "\n", encoding="utf-8")

        missing, written = [], 0
        index = []
        for r in rows:
            schema, table = r["lakehouse_schema"], r["lakehouse_table"]
            ddl = ref.get((r["mysql_db"], r["mysql_table"]))
            if not ddl:
                missing.append(f"{r['mysql_db']}.{r['mysql_table']}")
                continue
            sql = render(ddl, schema, table, r["mysql_db"], r["mysql_table"],
                         r["key"], r["job"], r["incremental_strategy"], variant, r["logical_db"])
            d = base / schema
            d.mkdir(parents=True, exist_ok=True)
            (d / f"{r['key']}__{r['job']}.sql").write_text(sql, encoding="utf-8")
            written += 1
            index.append((r["key"], r["job"], f"{schema}.{table}",
                          f"{r['mysql_db']}.{r['mysql_table']}", len(ddl) + 2,
                          r["incremental_strategy"]))

        idx = ["# 01-bronze-ddl 索引", "",
               f"变体 `{variant}` · {written} 张表 · 每张表一个 `.sql`，先跑 `00-create-schema.sql`。", "",
               "| key | job | 湖内表 | 源表 | 列数 | 增量策略 |",
               "|---|---|---|---|---:|---|"]
        idx += [f"| {k} | `{j}` | `{t}` | `{s}` | {n} | {st} |" for k, j, t, s, n, st in index]
        (base / "00-index.md").write_text("\n".join(idx) + "\n", encoding="utf-8")

        by_strategy = Counter(r["incremental_strategy"] for r in rows)
        print(f"[{variant}] {written} DDL files -> {base.relative_to(ROOT).as_posix()}")
        print("   " + "  ".join(f"{k}={v}" for k, v in sorted(by_strategy.items())))
        if missing:
            print(f"   ! 缺 DDL: {missing}")


if __name__ == "__main__":
    main()