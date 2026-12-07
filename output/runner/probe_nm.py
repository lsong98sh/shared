"""Measure n vs m for the shifted statement."""
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "runner"))
sys.path.insert(0, str(ROOT / "toolkit/tools"))

import realign_gold as R

job = "pams_reports_balance_ta_report_3.7"
gen = (ROOT / "new/06-gold-jobs" / f"S816__{job}.sql")
if not gen.exists():
    gen = next((ROOT / "new/04-silver-jobs").glob(f"*{job}.sql"))

t = gen.read_text(encoding="utf-8")
contract = R.load_contract(ROOT / "toolkit/contracts/report-contract.json")

import re
CTAS = re.compile(r"(?is)CREATE\s+OR\s+REPLACE\s+TABLE\s+([\w.`]+)[^\n]*?USING\s+DELTA\s+AS")
for m in CTAS.finditer(t):
    tbl = m.group(1).split(".")[-1].lower()
    if "ta_ar_account_balance_summary_ta" not in tbl:
        continue
    cols = contract.get(R.contract_key(tbl), [])
    body = t[m.end():]
    sel = R._find_top_keyword(body, "select")
    frm = R._find_top_keyword(body, "from", sel + 6)
    items = R._split_top(body[sel + 6:frm])
    print(f"表: {tbl}")
    print(f"  SELECT 项数 n={len(items)}  契约 m={len(cols)}  契约首列={cols[0] if cols else '-'}")
    print(f"  第 1 项: {items[0].strip()[:70]}")
    print(f"  第 2 项: {items[1].strip()[:70]}")
    break