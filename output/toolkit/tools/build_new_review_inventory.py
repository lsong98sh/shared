"""Build the per-job review inventory for the new (SAP) project."""
from __future__ import annotations

import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
P = ROOT / "new"

LAYER_DIRS = {
    "bronze": [("02-bronze-jobs", ("*.py",))],
    "silver": [("04-silver-jobs", ("*.sql", "*.py"))],
    "gold": [("06-gold-jobs", ("*.sql",))],
    "export": [("08-export-jobs", ("*.py",))],
}


def main() -> None:
    mp = list(csv.DictReader((P / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    items, seen = [], set()
    for r in mp:
        if r["layer"] == "export":
            continue
        k = (r["layer"], r["key"], r["job"])
        if k in seen:
            continue
        seen.add(k)
        files = []
        for d, pats in LAYER_DIRS.get(r["layer"], []):
            for pat in pats:
                # gold 的 16 张表只由 5 个节点产出，按作业名找文件
                names = {f"{r['key']}__{pat}", f"*__{r['job']}{pat.lstrip('*')}"}
                for nm in names:
                    files += [str(f.relative_to(ROOT)).replace("\\", "/")
                              for f in (P / d).rglob(nm)]
        items.append({
            "layer": r["layer"], "key": r["key"], "job": r["job"],
            "lakehouse_table": r["lakehouse_table"], "strategy": r["incremental_strategy"],
            "watermark": r["watermark_column"], "primary_keys": r["primary_keys"],
            "files": files,
        })
    for r in mp:
        if r["layer"] != "export":
            continue
        files = [str(f.relative_to(ROOT)).replace("\\", "/")
                 for f in (P / "08-export-jobs").rglob(f"{r['key']}__*")]
        items.append({
            "layer": "export", "key": r["key"], "job": r["job"],
            "lakehouse_table": r["lakehouse_table"], "strategy": "", "watermark": "",
            "primary_keys": "", "files": files,
        })

    out = P / "contracts/review-inventory.json"
    out.write_text(json.dumps(items, ensure_ascii=False, indent=1), encoding="utf-8")
    from collections import Counter
    print(f"inventory: {len(items)} -> {out.relative_to(ROOT)}")
    print("  by layer:", dict(Counter(i["layer"] for i in items)))
    print("  missing files:", sum(1 for i in items if not i["files"]))
    print("  keys:", json.dumps([f"{i['layer']}/{i['key']}" for i in items], ensure_ascii=False))


if __name__ == "__main__":
    main()