"""Export base tables: are they in the reference package under bmereportuat?"""
from __future__ import annotations

import csv
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]      # output/
REF = ROOT / "toolkit/refernces/业务库脚本"
C = re.compile(r"CREATE\s+TABLE\s+`([^`]+)`\.`([^`]+)`", re.I)

d: dict[str, set[str]] = {}
for f in REF.rglob("*.sql"):
    for m in C.finditer(f.read_text(encoding="utf-8", errors="replace")):
        d.setdefault(m.group(1), set()).add(m.group(2).lower())

rep = d.get("bmereportuat", set())
print(f"bmereportuat 表数: {len(rep)}")

for p in ("old", "new"):
    rows = [r for r in csv.DictReader((ROOT / p / "10-mapping/mapping.csv").open(encoding="utf-8-sig"))
            if r["layer"] == "export"]
    hit = [r for r in rows if r["target_mysql_table"][:-3].lower() in rep]
    print(f"  {p}: 出湖 {len(rows)} 张，基表命中 {len(hit)}")
    miss = [r["target_mysql_table"][:-3] for r in rows
            if r["target_mysql_table"][:-3].lower() not in rep]
    if miss:
        print(f"     缺 {len(miss)}: {miss}")

# 参考包里 bmereportuat 有哪些报表表
print("\nbmereportuat 里的 report_* 表：", len([t for t in rep if t.startswith("report_")]))
