"""Do the 16 export targets exist in SIT bmereport? And what does an export job hardcode?"""
from __future__ import annotations

import csv
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

d: dict[str, set[str]] = {}
for name in ("pams-db-sit.csv", "bme-db-sit.csv"):
    with (ROOT / name).open(encoding="utf-8-sig", errors="replace") as fh:
        for row in csv.reader(fh):
            if len(row) >= 2 and row[0].strip():
                d.setdefault(row[0].strip(), set()).add(row[1].strip().lower())

rep = d.get("bmereport", set())
print(f"bmereport 表数: {len(rep)}")

print("\n=== 出湖作业常量 ===")
f0 = sorted((ROOT / "new/08-export-jobs").glob("*.py"))[0]
for line in f0.read_text(encoding="utf-8").splitlines()[:40]:
    if re.match(r"^(ENV|TARGET|SOURCE|LOGICAL|BATCH|COLUMNS|[A-Z_]+ *=)", line.strip()):
        print("  " + line.strip()[:100])

print("\n=== 16 张目标表 vs bmereport ===")
for f in sorted((ROOT / "new/08-export-jobs").glob("*.py")):
    t = f.read_text(encoding="utf-8")
    db = re.search(r'TARGET_DB\s*=\s*"([^"]+)"', t)
    tb = re.search(r'TARGET_TABLE\s*=\s*"([^"]+)"', t)
    db, tb = (db.group(1) if db else "?"), (tb.group(1) if tb else "?")
    base = tb[:-3] if tb.endswith("_mf") else tb
    print(f"  {db:14s} {tb:46s} 同名源表在 bmereport: {base in rep}")
