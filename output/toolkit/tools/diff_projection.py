"""Diff one table's projection: baseline vs generated, to find dropped items."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "toolkit/tools"))
import realign_gold as R  # noqa: E402

BASE = ROOT / "toolkit/_baseline/prd_dataworks"
CTAS = re.compile(r"CREATE\s+OR\s+REPLACE\s+TABLE\s+([\w.]+)[^\n]*?USING\s+DELTA\s+AS", re.I | re.S)


def norm(s: str) -> str:
    s = re.sub(r"\s+", " ", s).strip().lower()
    s = re.sub(r"(?i)\s+as\s+[`\"]?\w+[`\"]?$", "", s)
    s = s.replace("`", "").replace('"', "")
    return s[:70]


def items_of(sql: str, sel_start: int) -> list[str]:
    seg = sql[sel_start:]
    sel = R._find_top_keyword(seg, "select")
    frm = R._find_top_keyword(seg, "from", sel + 6)
    return [norm(x) for x in R._split_top(seg[sel + 6:frm])]


def base_items(table: str) -> list[str]:
    pat = re.compile(rf"(?is)insert\s+(?:overwrite|into)\s+(?:table\s+)?[\w`\".]*?{re.escape(table)}\b"
                     rf"\s*(?:partition\s*\([^)]*\))?\s*(select\b)")
    for f in BASE.glob("*.sql"):
        t = f.read_text(encoding="utf-8", errors="replace")
        m = pat.search(t)
        if m:
            return items_of(t, m.start(1))
    return []


def gen_items(proj: str, job: str, table: str) -> list[str]:
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (ROOT / proj / d).glob(f"{job}__*.sql"):
            t = f.read_text(encoding="utf-8")
            for m in CTAS.finditer(t):
                if m.group(1).split(".")[-1].lower().endswith(table):
                    return items_of(t, m.end())
    return []


TARGETS = [
    ("old", "S001", "dtp_pams_agent_account_book_flow"),
    ("old", "S023", "dws_attractions_sales_report_ta_tmp2"),
    ("old", "S012", "fct_acct_book_flow_di"),
]

for proj, job, table in TARGETS:
    b = base_items(table)
    g = gen_items(proj, job, table)
    print(f"=== {proj}/{job} {table}: base {len(b)} / gen {len(g)} ===")
    for i in range(max(len(b), len(g))):
        bv = b[i] if i < len(b) else "<无>"
        gv = g[i] if i < len(g) else "<无>"
        flag = "" if bv == gv else "   <<<"
        if flag or i > 40:
            print(f"  #{i+1:3d} base={bv[:60]}")
            print(f"        gen ={gv[:60]}{flag}")
            if flag:
                break
    print()
