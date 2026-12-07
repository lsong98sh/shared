"""Analyse the two SIT inventory CSVs and check ingest + export coverage."""
from __future__ import annotations

import csv
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]      # output/
CSVS = ("pams-db-sit.csv", "bme-db-sit.csv")


def load() -> tuple[dict[str, set[str]], dict[str, set[str]]]:
    per_file, merged = {}, {}
    for name in CSVS:
        d: dict[str, set[str]] = {}
        with (ROOT / name).open(encoding="utf-8-sig", errors="replace") as fh:
            for row in csv.reader(fh):
                if len(row) >= 2 and row[0].strip():
                    d.setdefault(row[0].strip(), set()).add(row[1].strip().lower())
        per_file[name] = d
        for db, tabs in d.items():
            merged.setdefault(db, set()).update(tabs)
    return per_file, merged


def main() -> None:
    per_file, sit = load()
    for name, d in per_file.items():
        print(f"=== {name} ===")
        print(f"  库 {len(d)}，表 {sum(len(v) for v in d.values())}")
        for db, tabs in sorted(d.items(), key=lambda kv: -len(kv[1])):
            print(f"    {db:36s} {len(tabs):4d}")
        print()

    # 出湖目标
    for proj in ("old", "new"):
        print(f"=== {proj} 出湖 ===")
        rows = []
        for f in sorted((ROOT / proj / "08-export-jobs").glob("*.py")):
            t = f.read_text(encoding="utf-8")
            db = re.search(r'TARGET_DB\s*=\s*"([^"]+)"', t)
            tb = re.search(r'TARGET_TABLE\s*=\s*"([^"]+)"', t)
            rows.append((db.group(1) if db else "?", tb.group(1) if tb else "?"))
        mapped = sum(1 for f in (ROOT / proj / "08-export-jobs").glob("*.py")
                     if "MAPPING_KEY" in f.read_text(encoding="utf-8"))
        print(f"  作业 {len(rows)}，用 table-mapping 的 {mapped}")
        dbs = sorted({d for d, _ in rows})
        print(f"  目标库 {dbs}")
        for d in dbs:
            have = sit.get(d, set())
            targets = [t for dd, t in rows if dd == d]
            hit = [t for t in targets if t.lower() in have]
            print(f"    {d}: 库在清单中={'是' if d in sit else '否'}，"
                  f"已有 _mf 表 {len(hit)}/{len(targets)}")
            base = [t[:-3] for t in targets if t.endswith("_mf")]
            bh = [t for t in base if t.lower() in have]
            print(f"      去掉 _mf 的同名源表在库中: {len(bh)}/{len(base)}")
        print()


if __name__ == "__main__":
    main()