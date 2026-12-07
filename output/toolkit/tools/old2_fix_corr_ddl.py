"""修：更正表 DDL 应从 edh_raw 的实际 bronze 表生成（而不是旧工程 bronze DDL）。

edh_raw 是 SQL Server 语法 [col] TYPE；Delta 用 `col` TYPE。
"""
from __future__ import annotations

import json
import re
from pathlib import Path

OUT = Path(__file__).resolve().parents[2]
PROJ = OUT / "old2"
EDH = Path(r"E:\XJPprojects\shared\pre\edh_raw")

CORR = [
    ("S031", "silver_job_sit_correct_trans_order",
     "bme", "bronze_raw_bme_transaction_migration_test__trans_order"),
    ("S032", "silver_job_sit_correct_agent_buyer_created_tax_invoice",
     "pams", "bronze_raw_rwsdb_sit_agent__agent_buyer_created_tax_invoice"),
    ("S033", "silver_job_sit_correct_paymt_payment_mpgs_trans_record",
     "bme", "bronze_raw_bmepaymentsit__payment_mpgs_trans_record"),
]

TYPE_MAP = [
    (r"(?i)varchar\s*\(\s*\d+\s*\)", "STRING"),
    (r"(?i)nvarchar\s*\(\s*\d+\s*\)", "STRING"),
    (r"(?i)varchar\s*\(\s*max\s*\)", "STRING"),
    (r"(?i)char\s*\(\s*\d+\s*\)", "STRING"),
    (r"(?i)datetime2\s*\(\s*\d+\s*\)", "TIMESTAMP"),
    (r"(?i)datetime2", "TIMESTAMP"),
    (r"(?i)datetime", "TIMESTAMP"),
    (r"(?i)timestamptz", "TIMESTAMP"),
    (r"(?i)decimal\s*\(\s*(\d+)\s*,\s*(\d+)\s*\)", r"DECIMAL(\1,\2)"),
    (r"(?i)numeric\s*\(\s*(\d+)\s*,\s*(\d+)\s*\)", r"DECIMAL(\1,\2)"),
    (r"(?i)bigint", "BIGINT"),
    (r"(?i)smallint", "INT"),
    (r"(?i)tinyint", "INT"),
    (r"(?i)\bint\b", "INT"),
    (r"(?i)bit", "BOOLEAN"),
    (r"(?i)float", "DOUBLE"),
    (r"(?i)\breal\b", "FLOAT"),
    (r"(?i)varbinary\s*\(\s*\d+\s*\)", "BINARY"),
    (r"(?i)uniqueidentifier", "STRING"),
    (r"(?i)text", "STRING"),
    (r"(?i)ntext", "STRING"),
]


def spark_type(sql_type: str) -> str:
    t = sql_type.strip()
    for pat, rep in TYPE_MAP:
        t = re.sub(pat, rep, t)
    return re.sub(r"\s+", " ", t).strip()


def main() -> None:
    for key, table, schema, bronze in CORR:
        f = EDH / schema / "Tables" / f"{bronze}.sql"
        if not f.exists():
            print(f"  ! 缺 {f}")
            continue
        txt = f.read_text(encoding="utf-8", errors="replace")
        body = txt[txt.find("(") + 1: txt.rfind(")")]
        cols = []
        for line in body.splitlines():
            m = re.match(r"\s*\[([^\]]+)\]\s+([A-Za-z0-9_]+(?:\s*\([^)]*\))?)", line)
            if not m:
                continue
            name, typ = m.group(1), m.group(2)
            cols.append(f"    `{name.lower()}` {spark_type(typ)}")
        ddl = (f"-- 更正表：{table}\n"
               f"-- 列结构对齐 EDH_RAW 的 {schema}.bronze}\n".replace("}", "")) if False else None
        content = (
            f"-- 更正表：{table}\n"
            f"-- 源：{schema}.{bronze}（列结构照抄 EDH_RAW 的实际定义）\n"
            f"-- 作业用 CREATE OR REPLACE ... AS SELECT * FROM 源，实际列以源为准\n"
            f"CREATE TABLE IF NOT EXISTS parms.{table} (\n"
            + ",\n".join(cols) + "\n) USING DELTA;\n")
        (PROJ / "03-silver-ddl" / f"{table}.sql").write_text(content, encoding="utf-8")
        print(f"  {key}  {table:58s} {len(cols)} 列（源 {bronze}）")


if __name__ == "__main__":
    main()