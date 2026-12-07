"""Find hardcoded schema/table literals in the bronze jobs' state/audit writes."""
from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
P = ROOT / "old"

PAT = re.compile(r'"\s*(parms|bme)\s*"\s*,\s*"\s*(bronze_raw_\w+)\s*"')
tot = 0
per_file = []
for f in (P / "02-bronze-jobs").rglob("*.py"):
    t = f.read_text(encoding="utf-8")
    hits = PAT.findall(t)
    if hits:
        tot += len(hits)
        per_file.append((f.name, len(hits)))

print(f"字面量命中: {tot} 处，涉及 {len(per_file)} 个作业")
for n, c in per_file[:5]:
    print(f"  {n}: {c}")

# 看一个上下文
f = next((P / "02-bronze-jobs").rglob("*B004*.py"), None)
if f:
    t = f.read_text(encoding="utf-8")
    for m in PAT.finditer(t):
        s = max(0, m.start() - 90)
        print("  ...", t[s:m.end() + 8].replace("\n", " ")[-120:])
