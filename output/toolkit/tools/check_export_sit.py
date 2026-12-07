"""Check export (_mf) targets: hardcoded? present in the SIT inventory CSV?"""
from __future__ import annotations

import csv
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]      # output/


def load_sit() -> dict[str, set[str]]:
    d: dict[str, set[str]] = {}
    for name in ("mysql-results.csv", "mysql-results2.csv"):
        with (ROOT / name).open(encoding="utf-8-sig", errors="replace") as fh:
            for row in csv.reader(fh):
                if len(row) >= 2 and row[0].strip():
                    d.setdefault(row[0].strip(), set()).add(row[1].strip().lower())
    return d


def main() -> None:
    sit = load_sit()

    for proj in ("old", "new"):
        print(f"=== {proj} 出湖作业 ===")
        rows = []
        for f in sorted((ROOT / proj / "08-export-jobs").glob("*.py")):
            t = f.read_text(encoding="utf-8")
            db = re.search(r'TARGET_DB\s*=\s*"([^"]+)"', t)
            tb = re.search(r'TARGET_TABLE\s*=\s*"([^"]+)"', t)
            src = re.search(r'SOURCE_TABLE\s*=\s*"([^"]+)"', t)
            rows.append((
                db.group(1) if db else "?",
                tb.group(1) if tb else "?",
                src.group(1) if src else "?",
            ))
        hard = sum(1 for f in (ROOT / proj / "08-export-jobs").glob("*.py")
                   if 'MAPPING_KEY' in f.read_text(encoding="utf-8"))
        print(f"  作业 {len(rows)} 个，含 MAPPING_KEY 的 {hard} 个")

        missing_db = {db for db, _, _ in rows if db not in sit}
        print(f"  目标库: {sorted({r[0] for r in rows})}，CSV 里没有的: {sorted(missing_db) or '无'}")

        dbname = rows[0][0] if rows else ""
        have = sit.get(dbname, set())
        exist = [t for _, t, _ in rows if t.lower() in have]
        print(f"  {dbname} 里已存在的目标表: {len(exist)}/{len(rows)}")
        if exist:
            print(f"    已存在（CREATE 会跳过）：{exist[:6]}")
        # 源报表表（去掉 _mf）是否在库里
        base = [t[:-3] if t.endswith("_mf") else t for _, t, _ in rows]
        base_have = [t for t in base if t.lower() in have]
        print(f"  同名源报表表（去掉 _mf）在库里: {len(base_have)}/{len(base)}")
        print()


if __name__ == "__main__":
    main()