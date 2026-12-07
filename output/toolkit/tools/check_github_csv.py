"""Inventory the two downloaded CSVs and check them against old's ingest tables."""
from __future__ import annotations

import csv
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]      # output/


def load(name: str) -> dict[str, set[str]]:
    d: dict[str, set[str]] = defaultdict(set)
    with (ROOT / name).open(encoding="utf-8-sig", errors="replace") as fh:
        for row in csv.reader(fh):
            if len(row) >= 2 and row[0].strip():
                d[row[0].strip()].add(row[1].strip().lower())
    return d


c1 = load("mysql-results.csv")
c2 = load("mysql-results2.csv")

for name, d in (("mysql-results.csv", c1), ("mysql-results2.csv", c2)):
    print(f"=== {name} ===")
    print(f"  库 {len(d)} 个，表 {sum(len(v) for v in d.values())} 张")
    for db, tabs in sorted(d.items(), key=lambda kv: -len(kv[1]))[:12]:
        print(f"    {db:38s} {len(tabs):4d}")
    print()

# old 的入湖表
mp = list(csv.DictReader((ROOT / "old/10-mapping/mapping.csv").open(encoding="utf-8-sig")))
bronze = [r for r in mp if r["layer"] == "bronze"]
print(f"old 入湖表 {len(bronze)} 张，按逻辑库：")
for k, v in sorted(Counter(r["logical_db"] for r in bronze).items()):
    print(f"  {k:14s} {v}")

# 用「表名在任一库出现」的宽松口径统计
for name, d in (("mysql-results.csv", c1), ("mysql-results2.csv", c2)):
    alltabs = {t for v in d.values() for t in v}
    hit = [r for r in bronze if r["mysql_table"].lower() in alltabs]
    miss = [r for r in bronze if r["mysql_table"].lower() not in alltabs]
    print(f"\n{name}: 按表名（不分库）命中 {len(hit)}/{len(bronze)}")
    if miss:
        print("  缺:", ", ".join(f"{r['logical_db']}.{r['mysql_table']}" for r in miss[:12]))

# 精确到库：先看 csv 里哪些库名像 agent/user/payment/product/transaction
print("\n=== csv 里疑似业务库 ===")
for name, d in (("mysql-results.csv", c1), ("mysql-results2.csv", c2)):
    keys = [k for k in d if any(x in k.lower() for x in ("agent", "user", "payment", "product", "trans"))]
    print(f"  {name}: {sorted(keys)}")
