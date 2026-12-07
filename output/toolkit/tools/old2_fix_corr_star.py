"""更正作业的 SELECT * 也展开成显式列（列来自 edh_raw 的源表）。"""
from __future__ import annotations

import json
import re
from pathlib import Path

PROJ = Path(__file__).resolve().parents[2] / "old2"
EDH = Path(r"E:\XJPprojects\shared\pre\edh_raw")

JOBS = [
    ("S031__correct_trans_order", "bme",
     "bronze_raw_bme_transaction_migration_test__trans_order"),
    ("S032__correct_agent_buyer_created_tax_invoice", "pams",
     "bronze_raw_rwsdb_sit_agent__agent_buyer_created_tax_invoice"),
    ("S033__correct_paymt_payment_mpgs_trans_record", "bme",
     "bronze_raw_bmepaymentsit__payment_mpgs_trans_record"),
]


def cols_of(schema: str, table: str) -> list[str]:
    f = EDH / schema / "Tables" / f"{table}.sql"
    t = f.read_text(encoding="utf-8", errors="replace")
    body = t[t.find("(") + 1: t.rfind(")")]
    out = []
    for line in body.splitlines():
        m = re.match(r"\s*\[([^\]]+)\]", line)
        if m:
            out.append(m.group(1).lower())
    return out


def main() -> None:
    for stem, schema, table in JOBS:
        cols = cols_of(schema, table)
        listing = ",\n  ".join(cols)
        f = PROJ / "04-silver-jobs" / f"{stem}.sql"
        t = f.read_text(encoding="utf-8")
        t2 = re.sub(r"(?is)(SELECT\s+)\*\s*(FROM)", rf"\1\n  {listing}\n\2", t, count=1)
        f.write_text(t2, encoding="utf-8")

        nb = PROJ / "04-silver-jobs" / f"{stem}.ipynb"
        d = json.loads(nb.read_text(encoding="utf-8"))
        for c in d["cells"]:
            if c["cell_type"] != "code":
                continue
            src = "".join(c["source"])
            if re.search(r"(?is)SELECT\s+\*\s+FROM", src):
                src2 = re.sub(r"(?is)(SELECT\s+)\*\s*(FROM)", rf"\1\n  {listing}\n\2", src, count=1)
                c["source"] = src2.splitlines(keepends=True)
        nb.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
        print(f"  {stem}: {len(cols)} 列展开")


if __name__ == "__main__":
    main()