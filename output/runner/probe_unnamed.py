"""Why can't rws_all be named? List its unnamed projections."""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "toolkit/tools"))
import starexpand_v2 as S

f = ROOT / "new/04-silver-jobs/S012__pams_reports_attractions_sales_3.2.sql"
t = f.read_text(encoding="utf-8", errors="replace")

cm = S._cte_map(t)
print("CTE:", {k: len(v) for k, v in cm.items()})
print("rws_all 是否可命名:", "rws_all" in cm)

# 手工看 rws_all 的投影
i = t.find("rws_all as (")
open_idx = t.find("(", i)
end = S._scope_end(t, open_idx)
inner = t[open_idx + 1:end]
sel = S._find_kw(inner, "select")
frm = S._find_kw(inner, "from", sel + 6)
proj = inner[sel + 6:frm]
items = S._split_top(proj)
print(f"投影 {len(items)} 项")
bad = []
for k, it in enumerate(items):
    it = it.strip()
    import re
    m = re.search(r"(?i)\bas\s+`?(\w+)`?\s*$", it)
    if not m and not re.match(r"^`?\w+`?$", it) and not re.match(r"^`?\w+`?\s*\.\s*`?\w+`?$", it):
        bad.append((k + 1, it[-90:].replace("\n", " ")))
print(f"无法命名 {len(bad)} 项:")
for k, s in bad[:8]:
    print(f"  #{k}: ...{s}")