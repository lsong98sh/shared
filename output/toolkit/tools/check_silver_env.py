"""Verify silver now carries the env prefix, and nothing else broke."""
from __future__ import annotations

import csv
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ENV = "sit"

for proj in ("old", "new"):
    P = ROOT / proj
    mp = list(csv.DictReader((P / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    print(f"=== {proj} ===")
    for layer in ("bronze", "silver", "gold", "export"):
        rs = [r for r in mp if r["layer"] == layer]
        t = (rs[0]["lakehouse_table"] if layer != "export"
             else rs[0]["target_mysql_db"] + "." + rs[0]["target_mysql_table"]) if rs else "-"
        print(f"  {layer:7s} {len(rs):3d}  {t}")

    # 所有 silver 引用都带 env？
    bad = []
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (P / d).glob("*.sql"):
            for m in re.finditer(r"silver_job_(?!sit_)([\w.]+)", f.read_text(encoding="utf-8")):
                bad.append((f.name, m.group(0)))
    print(f"  未带环境串的 silver 引用: {len(bad)}", bad[:3])

    # 表名里的环境串（其它层不该有）
    env_in_name = [r["lakehouse_table"] for r in mp
                   if r["layer"] in ("bronze", "gold") and re.search(r"(sit|uat|prd)", r["lakehouse_table"], re.I)]
    print(f"  bronze/gold 含环境串: {len(env_in_name)}")

    # 种子与参考表
    ref = ROOT / "toolkit/contracts/reference-tables.json"
    import json
    d = json.loads(ref.read_text(encoding="utf-8"))
    print(f"  参考表带 env: {sum(1 for x in d['tables'] if x['table'].startswith('silver_job_' + ENV))}/{len(d['tables'])}")
    print()
