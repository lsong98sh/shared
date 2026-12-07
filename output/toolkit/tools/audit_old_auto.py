"""Automated cross-checks for output/old across the four audit goals.

G2 命名 / G3 增量 / G4 血缘 可以机器判；G1 语义一致性靠子代理。
"""
from __future__ import annotations

import csv
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]      # output/
P = ROOT / "old"

mp = list(csv.DictReader((P / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
print(f"=== 工程规模 === mapping {len(mp)} 行", dict(Counter(r["layer"] for r in mp)))

# ---------------- G2 命名
print("\n=== G2 命名规则 ===")
bad = []
for r in mp:
    t = r["lakehouse_table"]
    if re.search(r"(sit|uat|prd)", t, re.I) and r["layer"] != "silver":
        bad.append((r["key"], "表名含环境串", t))
    exp = {"bronze": "bronze_raw_", "silver": "silver_job_", "gold": "gold_report_"}.get(r["layer"])
    if exp and not t.startswith(exp):
        bad.append((r["key"], f"应以 {exp} 开头", t))
    if r["layer"] == "export" and not r["target_mysql_table"].endswith("_mf"):
        bad.append((r["key"], "出湖表缺 _mf", r["target_mysql_table"]))
print(f"  违规 {len(bad)} 处")
for b in bad[:10]:
    print("   ", b)

# ---------------- G3 增量
print("\n=== G3 增量同步 ===")
need_merge = [r for r in mp if r["layer"] == "bronze"
              and r["incremental_strategy"] not in ("FULL_ONLY_NO_TS", "FULL_ONLY_NO_PK")]
miss_merge, miss_wm, miss_state = [], [], []
for r in need_merge:
    f = next((P / "02-bronze-jobs").rglob(f"{r['key']}__*.py"), None)
    if not f:
        miss_merge.append((r["key"], "作业文件缺失"))
        continue
    t = f.read_text(encoding="utf-8")
    if "MERGE INTO" not in t and "delta.merge" not in t.lower():
        miss_merge.append((r["key"], "无 MERGE"))
    if "control_t_ingestion_state" not in t:
        miss_state.append(r["key"])
    if r["watermark_column"] and f"_last_watermark" not in t:
        miss_wm.append(r["key"])
print(f"  需增量 {len(need_merge)} 个；缺 MERGE {len(miss_merge)}；缺状态表 {len(miss_state)}；缺水位读取 {len(miss_wm)}")
for x in miss_merge[:6]:
    print("   ", x)

# ---------------- G4 血缘
print("\n=== G4 处理顺序 ===")
produced = {r["lakehouse_table"].lower() for r in mp}
CRE = re.compile(r"(?im)^\s*(?:CREATE\s+OR\s+REPLACE\s+TABLE|INSERT\s+INTO|MERGE\s+INTO)\s+([\w.]+)")
REF = re.compile(r"(?i)\b(parms|bme)\.([a-z0-9_]+)")
refs = json.loads((ROOT / "toolkit/contracts/reference-tables.json").read_text(encoding="utf-8")) \
    if (ROOT / "toolkit/contracts/reference-tables.json").exists() else {"tables": []}
produced |= {t["table"].lower() for t in refs.get("tables", [])}
reads = set()
for d in ("04-silver-jobs", "06-gold-jobs"):
    for f in (P / d).glob("*.sql"):
        t = f.read_text(encoding="utf-8")
        for m in CRE.finditer(t):
            produced.add(m.group(1).split(".")[-1].lower())
        reads |= {m.group(2).lower() for m in REF.finditer(t)}
for tpl in (ROOT / "toolkit/templates").glob("*.py"):
    for m in re.finditer(r'(?m)^OUT_\w+\s*=\s*"([\w.]+)"', tpl.read_text(encoding="utf-8")):
        produced.add(m.group(1).split(".")[-1].lower())
dangling = sorted(reads - produced)
print(f"  悬空读表 {len(dangling)}: {dangling[:6]}")

# pipeline 分层：每层只依赖已完成的层
man = P / "09-orchestration/manifests/item-map.csv"
rows = list(csv.DictReader(man.open(encoding="utf-8-sig"))) if man.exists() else []
lv = {r["key"]: r.get("level", "") for r in rows}
print(f"  item-map {len(rows)} 行，level 空值 {sum(1 for v in lv.values() if v == '')}")

# 编排：activity 的 dependsOn 是否都指向同文件内的 activity
prob = []
for f in sorted((P / "09-orchestration/pipelines").glob("*.json")):
    d = json.loads(f.read_text(encoding="utf-8"))
    names = {a["name"] for a in d["properties"]["activities"]}
    for a in d["properties"]["activities"]:
        for dep in a.get("dependsOn", []):
            if dep.get("activity") not in names:
                prob.append((f.stem, a["name"], dep.get("activity")))
print(f"  pipeline 跨文件/悬空依赖 {len(prob)} 处")
for x in prob[:6]:
    print("   ", x)

# 占位符
ph = Counter()
for f in (P / "09-orchestration/pipelines").glob("*.json"):
    for m in re.finditer(r"@@(\w+)@@", f.read_text(encoding="utf-8")):
        ph[m.group(1).split("_")[0]] += 1
print("  占位符:", dict(ph))
