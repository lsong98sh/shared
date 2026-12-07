"""old vs new 的入湖表差异清单。"""
from __future__ import annotations

import csv
from pathlib import Path

OUT = Path(__file__).resolve().parents[2]


def load(proj: str) -> dict[str, dict]:
    return {r["job"]: r for r in csv.DictReader((OUT / proj / "10-mapping/mapping.csv").open(encoding="utf-8-sig"))
            if r["layer"] == "bronze"}


o, n = load("old"), load("new")
print(f"old {len(o)} 张 / new {len(n)} 张 / 差 {len(n)-len(o)}\n")

print("=== new 独有（SAP 新增）===")
for j in sorted(set(n) - set(o)):
    r = n[j]
    print(f"  {r['key']:5s} {r['logical_db']:12s} {r['mysql_table']}")

print("\n=== old 独有 ===")
for j in sorted(set(o) - set(n)):
    r = o[j]
    print(f"  {r['key']:5s} {r['logical_db']:12s} {r['mysql_table']}")

print("\n=== 同作业但源表不同 ===")
d = [(j, o[j]['mysql_table'], n[j]['mysql_table']) for j in set(o) & set(n)
     if o[j]['mysql_table'] != n[j]['mysql_table']]
for j, a, b in d:
    print(f"  {j:50s} old={a}  new={b}")
print(f"  （{len(d)} 个）")

print("\n=== 按 logical_db 汇总 ===")
import collections
co = collections.Counter(r['logical_db'] for r in o.values())
cn = collections.Counter(r['logical_db'] for r in n.values())
print(f"  {'库':14s}{'old':>5}{'new':>5}{'差':>4}")
for k in sorted(set(co) | set(cn)):
    print(f"  {k:14s}{co.get(k,0):>5}{cn.get(k,0):>5}{cn.get(k,0)-co.get(k,0):>4}")