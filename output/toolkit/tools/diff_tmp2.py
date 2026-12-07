"""Compare baseline vs generated projection tails for one table (tmp2)."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "toolkit/tools"))
import realign_gold as R  # noqa: E402

BASE = ROOT / "toolkit/_baseline/prd_dataworks"


def strip_comments(s: str) -> str:
    return re.sub(r"--[^\n]*", " ", s)


def norm(s: str) -> str:
    s = strip_comments(s)
    s = re.sub(r"\s+", " ", s).strip().lower()
    s = re.sub(r"(?i)\s+as\s+[`\"]?\w+[`\"]?$", "", s)
    return s.replace("`", "").replace('"', "")[:60]


def items(sql: str, sel_start: int) -> list[str]:
    seg = sql[sel_start:]
    sel = R._find_top_keyword(seg, "select")
    frm = R._find_top_keyword(seg, "from", sel + 6)
    return [norm(x) for x in R._split_top(seg[sel + 6:frm]) if norm(x)]


# baseline
t = (BASE / "pams_reports_attractions_sales_3.2.sql").read_text(encoding="utf-8", errors="replace")
m = re.search(r"(?is)insert\s+overwrite\s+(?:table\s+)?[\w`\".]*?ta_tmp2\b\s*(?:partition\s*\([^)]*\))?\s*(select\b)", t)
b = items(t, m.start(1))

# generated
f = next((ROOT / "old/06-gold-jobs").glob("S023__*.sql"))
g = f.read_text(encoding="utf-8")
cm = re.search(r"(?is)CREATE\s+OR\s+REPLACE\s+TABLE\s+[\w.]*ta_tmp2\b[^\n]*?USING\s+DELTA\s+AS", g)
gg = items(g, cm.end())

print(f"baseline {len(b)} / generated {len(gg)}")
print("\nbaseline 尾 4:")
for x in b[-4:]:
    print("   ", x)
print("generated 尾 4:")
for x in gg[-4:]:
    print("   ", x)

# 找第一处错位
for i in range(min(len(b), len(gg))):
    if b[i] != gg[i]:
        print(f"\n第一处不同 #{i+1}:")
        print("  base:", b[i])
        print("  gen :", gg[i])
        for k in range(max(0, i - 1), min(len(b), i + 3)):
            print(f"    base#{k+1}: {b[k][:60]}")
            print(f"    gen #{(k if k < len(gg) else -1)+1}: {gg[k][:60] if k < len(gg) else '-'}")
        break
