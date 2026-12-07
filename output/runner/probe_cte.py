"""Why aren't new's CTE * expanded? Probe _cte_map on the real file."""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "toolkit/tools"))
import starexpand_v2 as S

f = ROOT / "new/04-silver-jobs/S013__pams_reports_balance_report_3.3.1.sql"
t = f.read_text(encoding="utf-8", errors="replace")

cm = S._cte_map(t)
print("CTE 名 -> 列数:", {k: len(v) for k, v in cm.items()})

dm = S._derived_map(t)
print("派生表:", {k: len(v) for k, v in dm.items()})

reg = S.__dict__.get("load_project_columns")
# 检查 ars_f / ews_f 是否在其中
for nm in ("ars_f", "ews_f", "ars_w", "r", "t"):
    print(f"  {nm}: cte={len(cm.get(nm, []))} derived={len(dm.get(nm, []))}")

# 打印 ars_f 的定义片段
i = t.find("ars_f as (")
if i > 0:
    print("\nars_f 定义前 300 字:")
    print(t[i:i + 300])