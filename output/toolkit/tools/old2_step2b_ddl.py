"""修 DDL 列体提取：先定位 CREATE TABLE，再找它后面的左括号。"""
from __future__ import annotations

import json
import re
from pathlib import Path

OUT = Path(__file__).resolve().parents[2]
PROJ = OUT / "old2"
MAP = json.loads((PROJ / "contracts/bronze-replace.json").read_text(encoding="utf-8"))

CORR = [
    ("S031", "silver_corrected_trans_order",
     "bronze_raw_transaction_trans_order",
     "B037__dtp_pams_trans_trans_order_f.sql"),
    ("S032", "silver_corrected_agent_buyer_created_tax_invoice",
     "bronze_raw_agent_agent_buyer_created_tax_invoice",
     "B004__dtp_pams_agent_agent_buyer_created_tax_invoice_f.sql"),
    ("S033", "silver_corrected_paymt_payment_mpgs_trans_record",
     "bronze_raw_payment_payment_mpgs_trans_record",
     "B022__dtp_pams_paymt_payment_mpgs_trans_record_f.sql"),
]


def find_ddl(name: str) -> Path | None:
    for f in (PROJ / "01-bronze-ddl").rglob(name):
        return f
    return None


def body_of(path: Path) -> str:
    t = path.read_text(encoding="utf-8")
    m = re.search(r"(?is)CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+[\w.`]+?\s*\(", t)
    if not m:
        raise ValueError(f"{path.name}: 找不到 CREATE TABLE")
    i = m.end() - 1
    depth, j = 0, i
    while j < len(t):
        if t[j] == "(":
            depth += 1
        elif t[j] == ")":
            depth -= 1
            if depth == 0:
                break
        j += 1
    return t[i + 1:j]


def main() -> None:
    ddl_dir = PROJ / "03-silver-ddl"
    for key, table, ours, ddl_name in CORR:
        p = find_ddl(ddl_name)
        if not p:
            print(f"  ! 缺 {ddl_name}")
            continue
        body = body_of(p)
        cols = len(re.findall(r"^\s*`", body, re.M))
        (ddl_dir / f"{table}.sql").write_text(
            f"-- 更正表：{table}（列结构与 bronze 源一致）\n"
            f"-- 源：{MAP[ours]}\n"
            f"CREATE TABLE IF NOT EXISTS parms.{table} (\n{body}\n) USING DELTA;\n",
            encoding="utf-8")
        print(f"  {key}  {table:56s} {cols} 列")


if __name__ == "__main__":
    main()