"""Verify the P0 fixes landed in the regenerated artifacts."""
from __future__ import annotations

import json
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]      # output/


def check(proj: str) -> None:
    P = ROOT / proj
    print(f"=== {proj} ===")

    # 1) 入湖 MODE 映射
    jobs = list((P / "02-bronze-jobs").rglob("*.py"))
    mapped = sum(1 for f in jobs if "_MODE_BY_STRATEGY" in f.read_text(encoding="utf-8"))
    print(f"  入湖作业 {len(jobs)}，含 MODE 映射 {mapped}")

    # 2) 出湖 overwrite
    exp = list((P / "08-export-jobs").glob("*.py"))
    ow = sum(1 for f in exp if '"overwrite"' in f.read_text(encoding="utf-8"))
    ap = sum(1 for f in exp if '.mode("append")' in f.read_text(encoding="utf-8"))
    print(f"  出湖作业 {len(exp)}，overwrite {ow}，append {ap}")

    # 3) 编排：activity 重名 / parameters
    dup_total, no_param = 0, 0
    for f in sorted((P / "09-orchestration/pipelines").glob("*.json")):
        d = json.loads(f.read_text(encoding="utf-8"))
        props = d["properties"]
        names = [a["name"] for a in props["activities"]]
        dup = [n for n, c in Counter(names).items() if c > 1]
        if dup:
            dup_total += len(dup)
            print(f"    [重名] {f.stem}: {dup[:3]}")
        if "parameters" not in props:
            no_param += 1
            print(f"    [缺 parameters] {f.stem}")
    print(f"  重名 activity {dup_total}，缺 parameters 的 pipeline {no_param}")

    # 4) B004 过滤
    seed = P / "01-bronze-ddl/02-seed-table-mapping.sql"
    if seed.exists():
        t = seed.read_text(encoding="utf-8")
        for line in t.splitlines():
            if "'B004'" in line:
                print(f"  B004 filter -> {'type' in line and 'redress' or line.split(chr(44))[-4].strip()[:60]}")
                break


for p in ("old", "new"):
    check(p)
    print()
