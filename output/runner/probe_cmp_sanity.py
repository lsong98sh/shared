"""反向验证：故意改坏生成物，确认 sqlcompare 能抓到。

做法：复制一份 old/04-silver-jobs，把某条语句里的一个列引用删掉，
再跑比对，期望出现 MISSING_COL。
"""
from __future__ import annotations

import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "runner"))

import sqlcompare as C

SRC = ROOT / "old/04-silver-jobs"
DST = ROOT / "old/04-silver-jobs/_tamper_check"

job = "S013__pams_generate_attractions_pre_tables_2.2.1.sql"
src_file = SRC / job
text = src_file.read_text(encoding="utf-8")

# 找一个真实列引用，替换成常量（模拟「丢列」）
cand = re.search(r"\ba\.(ORDER_SOURCE_CHANNEL|trans_channel|country|order_no)\b", text)
if not cand:
    print("找不到可改的列")
    sys.exit(1)
col = cand.group(0)
tampered = text.replace(col, "'TAMPERED'", 1)
print(f"篡改：{col} -> 'TAMPERED'")

base = C.collect(ROOT / "old", "base")
bs = base.get("pams_generate_attractions_pre_tables_2.2.1")
gs = C.sql_stmts(tampered)
print(f"基线语句 {len(bs)}，篡改后语句 {len(gs)}")

hit = False
for k, (b, g) in enumerate(zip(bs, gs), 1):
    bf, gf = C.features(b), C.features(g)
    if not bf or not gf:
        continue
    miss = sorted(bf["cols"] - gf["cols"])
    if miss:
        print(f"  #{k} 检出 MISSING_COL: {miss[:6]}")
        hit = True

print("\n结果:", "检出（工具有效）" if hit else "未检出（工具失效）")