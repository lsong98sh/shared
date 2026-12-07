"""Precise check: old ingest tables vs the SIT inventory in the two GitHub CSVs.

SIT 的物理库名与 UAT 不同，映射如下（据 CSV 里的库名推断）：
  agent       -> rwsdb_sit_agent
  user        -> rwsdb_sit_user
  payment     -> bmepaymentsit
  product     -> bme-product-migration-test
  transaction -> bme-transaction-migration-test
  report      -> bmereport
"""
from __future__ import annotations

import csv
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

SIT_DB = {
    "agent": "rwsdb_sit_agent",
    "user": "rwsdb_sit_user",
    "payment": "bmepaymentsit",
    "product": "bme-product-migration-test",
    "transaction": "bme-transaction-migration-test",
    "report": "bmereport",
}


def load_all() -> dict[str, set[str]]:
    d: dict[str, set[str]] = defaultdict(set)
    for name in ("mysql-results.csv", "mysql-results2.csv"):
        with (ROOT / name).open(encoding="utf-8-sig", errors="replace") as fh:
            for row in csv.reader(fh):
                if len(row) >= 2 and row[0].strip():
                    d[row[0].strip()].add(row[1].strip().lower())
    return d


def main() -> None:
    sit = load_all()
    mp = list(csv.DictReader((ROOT / "old/10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    bronze = [r for r in mp if r["layer"] == "bronze"]

    print(f"{'逻辑库':<12}{'SIT 库':<32}{'入湖':>5}{'命中':>5}{'缺':>4}")
    print("-" * 66)
    total = hit_total = 0
    missing = []
    for logical, dbname in SIT_DB.items():
        rows = [r for r in bronze if r["logical_db"] == logical]
        if not rows:
            continue
        if dbname not in sit:
            print(f"{logical:<12}{dbname:<32}{len(rows):>5}{0:>5}{len(rows):>4}   (库不存在)")
            missing += [(logical, dbname, r["mysql_table"]) for r in rows]
            total += len(rows)
            continue
        have = sit[dbname]
        hit = [r for r in rows if r["mysql_table"].lower() in have]
        miss = [r for r in rows if r["mysql_table"].lower() not in have]
        print(f"{logical:<12}{dbname:<32}{len(rows):>5}{len(hit):>5}{len(miss):>4}")
        total += len(rows)
        hit_total += len(hit)
        missing += [(logical, dbname, r["mysql_table"]) for r in miss]

    print("-" * 66)
    print(f"{'合计':<12}{'':<32}{total:>5}{hit_total:>5}{len(missing):>4}")
    print(f"\n覆盖率：{hit_total}/{total} = {hit_total/total*100:.0f}%")

    if missing:
        print("\n缺的表：")
        for logical, dbname, t in missing:
            print(f"  {logical:<12}{dbname:<32}{t}")

    # 顺带看看 new 工程
    print("\n=== new 工程 ===")
    nm = list(csv.DictReader((ROOT / "new/10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    nb = [r for r in nm if r["layer"] == "bronze"]
    nh = 0
    nmiss = []
    for r in nb:
        db = SIT_DB.get(r["logical_db"], "")
        if db in sit and r["mysql_table"].lower() in sit[db]:
            nh += 1
        else:
            nmiss.append((r["logical_db"], db, r["mysql_table"]))
    print(f"  入湖 {len(nb)} 张，命中 {nh}，缺 {len(nmiss)}")
    if nmiss:
        for logical, db, t in nmiss[:15]:
            print(f"    {logical:<12}{db:<32}{t}")


if __name__ == "__main__":
    main()