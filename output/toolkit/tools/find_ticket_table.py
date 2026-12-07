"""Is there a CREATE TABLE for ticket_product_detail in the MySQL reference package?"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REF = ROOT / "toolkit/refernces/业务库脚本"
pat = re.compile(r"CREATE\s+TABLE\s+`([^`]+)`\.`([^`]+)`", re.I)

found = []
dbs = set()
for f in REF.rglob("*.sql"):
    t = f.read_text(encoding="utf-8", errors="replace")
    for m in pat.finditer(t):
        dbs.add(m.group(1))
        if "ticket" in m.group(2).lower():
            found.append((m.group(1), m.group(2)))

print("product 库名候选:", [d for d in dbs if "product" in d.lower()])
print("含 ticket 的表:", found[:10])

# 该表在 SIT 清单里吗
import csv
for name in ("pams-db-sit.csv", "bme-db-sit.csv"):
    p = ROOT / name
    if not p.exists():
        continue
    hit = [r for r in csv.reader(p.open(encoding="utf-8-sig", errors="replace"))
           if len(r) >= 2 and "ticket_product_detail" in r[1]]
    print(f"{name}: {hit[:3]}")
