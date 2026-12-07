"""Inspect the tmp2 CTAS in old/S023: how many projection items vs DW DDL columns."""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "toolkit/tools"))
import realign_gold as R  # noqa: E402
import dwtables  # noqa: E402

CTAS = re.compile(r"CREATE\s+OR\s+REPLACE\s+TABLE\s+([\w.]+)[^\n]*?USING\s+DELTA\s+AS", re.I | re.S)
f = next((ROOT / "old/06-gold-jobs").glob("S023__*.sql"))
t = f.read_text(encoding="utf-8")
dw = dwtables.load(ROOT.parent / "dataworks-new/src/tables")

for m in CTAS.finditer(t):
    tbl = m.group(1).split(".")[-1].lower()
    if "tmp2" not in tbl:
        continue
    nxt = CTAS.search(t, m.end())
    seg = t[m.end(): nxt.start() if nxt else len(t)]
    sel = R._find_top_keyword(seg, "select")
    frm = R._find_top_keyword(seg, "from", sel + 6)
    items = R._split_top(seg[sel + 6:frm])
    print(f"表: {tbl}")
    print(f"  SELECT 项数: {len(items)}")
    print(f"  首项: {items[0].strip()[:90]}")
    key = tbl.replace("silver_job_sit_", "")
    cols = dw.get(key, [])
    print(f"  DW DDL 列数: {len(cols)}  首列: {cols[0] if cols else '-'}")
    break
