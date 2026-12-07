"""Inspect the two COL_COUNT_DROP in new's balance_ta_report_3.7."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "runner"))
import sqlcompare as C

job = "pams_reports_balance_ta_report_3.7"
base = C.collect(ROOT / "new", "base")[job]
gen = C.collect(ROOT / "new", "gen")[job]

for idx, col in ((2, "transaction_date"), (4, "invoice_date")):
    print(f"=== 语句 #{idx+1} 列 {col} ===")
    b, g = base[idx], gen[idx]
    for label, s in (("base", b), ("gen ", g)):
        hits = [m.start() for m in re.finditer(rf"\b{col}\b", s, re.I)]
        print(f"  {label}: {len(hits)} 处")
        for h in hits[:6]:
            ln = s[:h].count("\n") + 1
            seg = s[max(0, h - 70):h + 30].replace("\n", " ")
            print(f"     L{ln}: ...{seg[-95:]}")
    print()