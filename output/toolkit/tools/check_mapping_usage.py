"""Does output/old actually use the table-mapping config everywhere?"""
from __future__ import annotations

import csv
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]      # output/
P = ROOT / "old"

mp = list(csv.DictReader((P / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
print(f"mapping {len(mp)} 行", dict(Counter(r["layer"] for r in mp)))

# ---------- 入湖
bronze = [r for r in mp if r["layer"] == "bronze"]
jobs = {}
for r in bronze:
    f = next((P / "02-bronze-jobs").rglob(f"{r['key']}__*.py"), None)
    if f:
        jobs[r["key"]] = f
print(f"\n=== 入湖 {len(bronze)} 张 ===")
print(f"  作业文件 {len(jobs)}")
use_map = sum(1 for f in jobs.values() if "framework.t_table_mapping" in f.read_text(encoding="utf-8"))
hard = [(k, f.name) for k, f in jobs.items()
        if re.search(r'(?:parms|bme)\.bronze_raw_\w+\s*"', f.read_text(encoding="utf-8"))]
print(f"  读了 t_table_mapping: {use_map}/{len(jobs)}")
print(f"  仍有写死湖表名: {len(hard)}")
print(f"  有 MAPPING_KEY: {sum(1 for f in jobs.values() if 'MAPPING_KEY' in f.read_text(encoding='utf-8'))}/{len(jobs)}")

seed = P / "01-bronze-ddl/02-seed-table-mapping.sql"
rows = [l for l in seed.read_text(encoding="utf-8").splitlines() if l.startswith("INSERT")]
print(f"  种子 INSERT: {len(rows)} 行（期望 {len(bronze)}）")

# 种子里的 key 集合 vs mapping
seed_keys = {re.search(r"VALUES \('sit', '(\w+)'", l).group(1) for l in rows if re.search(r"VALUES \('sit', '(\w+)'", l)}
map_keys = {r["key"] for r in bronze}
print(f"  key 对齐: 种子多 {sorted(seed_keys - map_keys)[:5]}，种子少 {sorted(map_keys - seed_keys)[:5]}")

# ---------- 出湖
exp = [r for r in mp if r["layer"] == "export"]
ejobs = {r["key"]: next((P / "08-export-jobs").glob(f"{r['key']}__*.py"), None) for r in exp}
eok = sum(1 for f in ejobs.values() if f and "framework.t_export_mapping" in f.read_text(encoding="utf-8"))
print(f"\n=== 出湖 {len(exp)} 张 ===")
print(f"  读了 t_export_mapping: {eok}/{len(exp)}")
print(f"  有 MAPPING_KEY: {sum(1 for f in ejobs.values() if f and 'MAPPING_KEY' in f.read_text(encoding='utf-8'))}/{len(exp)}")
ehard = sum(1 for f in ejobs.values() if f and re.search(r'TARGET_TABLE\s*=\s*"', f.read_text(encoding="utf-8")))
print(f"  仍有写死 TARGET_TABLE: {ehard}")

eseed = P / "07-export-ddl/00-seed-export-mapping.sql"
erows = [l for l in eseed.read_text(encoding="utf-8").splitlines() if l.startswith("INSERT")]
print(f"  种子 INSERT: {len(erows)} 行（期望 {len(exp)}）")

# ---------- 建表
schema = (P / "01-bronze-ddl/00-create-schema.sql").read_text(encoding="utf-8")
print(f"\n=== 框架表 ===")
for t in ("t_connection", "t_table_mapping", "t_export_mapping"):
    print(f"  framework.{t}: {'有' if t in schema else '缺'}")

# ---------- 中间层/报表层是否用了映射（不应该用，它们由血缘驱动）
print(f"\n=== 计算层 ===")
sil = [r for r in mp if r["layer"] == "silver"]
sil_use = 0
for r in sil:
    files = list((P / "04-silver-jobs").glob(r["key"] + "__*"))
    if any("t_table_mapping" in f.read_text(encoding="utf-8") for f in files):
        sil_use += 1
print(f"  silver {len(sil)} 个作业，含 t_table_mapping 的 {sil_use}（应为 0：计算层由血缘驱动）")
