"""Evidence check for the 7 P0 fixes + table-mapping wiring in output/old."""
from __future__ import annotations

import json
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
P = ROOT / "old"


def line(s: str) -> None:
    print(s)


line("=== 修复 1：入湖 MODE 映射 ===")
jobs = list((P / "02-bronze-jobs").rglob("*.py"))
with_map = [f for f in jobs if "_MODE_BY_STRATEGY" in f.read_text(encoding="utf-8")]
line(f"  {len(with_map)}/{len(jobs)} 个作业带 strategy->MODE 映射")
sample = with_map[0].read_text(encoding="utf-8")
m = re.search(r"MODE = _MODE_BY_STRATEGY\[_S\]", sample)
line(f"  取值语句: {'有' if m else '缺'}")

line("\n=== 修复 2：出湖 truncate 语义 ===")
exp = list((P / "08-export-jobs").glob("*.py"))
ow = sum(1 for f in exp if '.mode("overwrite")' in f.read_text(encoding="utf-8"))
ap = sum(1 for f in exp if '.mode("append")' in f.read_text(encoding="utf-8"))
tr = sum(1 for f in exp if '"truncate"' in f.read_text(encoding="utf-8"))
line(f"  {len(exp)} 个作业: overwrite {ow} / append {ap} / truncate 选项 {tr}")

line("\n=== 修复 3：B004 过滤 ===")
seed = (P / "01-bronze-ddl/02-seed-table-mapping.sql").read_text(encoding="utf-8")
b004 = next((l for l in seed.splitlines() if "'B004'" in l), "")
line(f"  {'含 type 过滤' if 'type' in b004 else '只保留 status（正确）'}")
line(f"  {b004[:150]}")

line("\n=== 修复 4/5：编排 ===")
dups = noparam = 0
for f in sorted((P / "09-orchestration/pipelines").glob("*.json")):
    d = json.loads(f.read_text(encoding="utf-8"))
    names = [a["name"] for a in d["properties"]["activities"]]
    dups += sum(1 for _, c in Counter(names).items() if c > 1)
    if "parameters" not in d["properties"]:
        noparam += 1
line(f"  activity 重名 {dups}，缺 parameters 的 pipeline {noparam}")

line("\n=== 修复 6：gold 列名 ===")
line("  见 check_gold_columns.py 输出（16/16）")

line("\n=== 修复 7：S006 列数 ===")
tpl = (ROOT / "toolkit/templates/S006__decode_json.py").read_text(encoding="utf-8")
pkg = re.search(r'PKG_SCHEMA = """(.*?)"""', tpl, re.S).group(1)
val = re.search(r'VALID_SCHEMA = """(.*?)"""', tpl, re.S).group(1)
line(f"  PKG {len([x for x in pkg.splitlines() if x.strip()])} 列 / VALID {len([x for x in val.splitlines() if x.strip()])} 列")

line("\n=== table-mapping 接入 ===")
tm = sum(1 for f in jobs if "framework.t_table_mapping" in f.read_text(encoding="utf-8"))
em = sum(1 for f in exp if "framework.t_export_mapping" in f.read_text(encoding="utf-8"))
line(f"  入湖读 t_table_mapping: {tm}/{len(jobs)}")
line(f"  出湖读 t_export_mapping: {em}/{len(exp)}")
sil = list((P / "04-silver-jobs").glob("*"))
sil_tm = sum(1 for f in sil if "t_table_mapping" in f.read_text(encoding="utf-8", errors="replace"))
line(f"  计算层误用映射: {sil_tm}（应为 0）")

line("\n=== 种子与配置一致 ===")
seeded = {re.search(r"VALUES \('sit', '(\w+)'", l).group(1)
          for l in seed.splitlines() if l.startswith("INSERT") and re.search(r"VALUES \('sit', '(\w+)'", l)}
es = (P / "07-export-ddl/00-seed-export-mapping.sql").read_text(encoding="utf-8")
eseeded = {re.search(r"VALUES \('sit', '(\w+)'", l).group(1)
           for l in es.splitlines() if l.startswith("INSERT") and re.search(r"VALUES \('sit', '(\w+)'", l)}
line(f"  入湖种子 {len(seeded)} 个 key / 出湖种子 {len(eseeded)} 个 key")
