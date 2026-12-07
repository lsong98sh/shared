"""Check whether every old-project ingest table appears in output/sit-db.txt."""
from __future__ import annotations

import csv
import re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TXT = ROOT / "sit-db.txt"


def parse_sit() -> dict[str, set[str]]:
    dbs: dict[str, set[str]] = {}
    cur = None
    for raw in TXT.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line:
            continue
        if line.endswith(":"):
            cur = line[:-1]
            dbs[cur] = set()
        elif cur:
            dbs[cur].add(line.lower())
    return dbs


def main() -> None:
    sit = parse_sit()
    print("sit-db.txt 里的库:")
    for db, tabs in sit.items():
        print(f"  {db:22s} {len(tabs)} 张表")

    mp = list(csv.DictReader((ROOT / "old/10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    bronze = [r for r in mp if r["layer"] == "bronze"]
    print(f"\nold 入湖表 {len(bronze)} 张，按逻辑库:")
    for k, v in sorted(Counter(r["logical_db"] for r in bronze).items()):
        print(f"  {k:14s} {v}")

    # 逻辑库 -> sit 库名（文件里只出现了 agent / user 两个）
    guess = {"agent": "rwsdb_sit_agent", "user": "rwsdb_sit_user"}
    by_db = defaultdict(list)
    for r in bronze:
        by_db[r["logical_db"]].append(r)

    print("\n=== 逐库核对 ===")
    missing_db, missing_tbl = [], []
    for db, rows in sorted(by_db.items()):
        sitdb = guess.get(db)
        if sitdb is None or sitdb not in sit:
            missing_db.append((db, len(rows)))
            print(f"  {db:14s} 整个库不在 sit-db.txt 里（{len(rows)} 张表）")
            continue
        have = sit[sitdb]
        miss = [r["mysql_table"].lower() for r in rows if r["mysql_table"].lower() not in have]
        ok = len(rows) - len(miss)
        print(f"  {db:14s} {sitdb:20s} 命中 {ok}/{len(rows)}")
        for m in miss:
            missing_tbl.append((db, m))
            print(f"      缺 {m}")

    print("\n=== 汇总 ===")
    covered = sum(len(v) for k, v in by_db.items() if k in guess and guess[k] in sit)
    print(f"  文件覆盖到的入湖表：{covered} / {len(bronze)}")
    print(f"  整个未覆盖的库：{[d for d, _ in missing_db]}（共 {sum(n for _, n in missing_db)} 张表）")
    if missing_tbl:
        print(f"  库在、表缺失：{len(missing_tbl)} 张 → {missing_tbl[:10]}")


if __name__ == "__main__":
    main()