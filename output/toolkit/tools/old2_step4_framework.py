"""补回 framework 建表与连接种子（出湖作业需要）。

入湖相关的表（t_table_mapping 的种子、水位/漂移审计）在 old2 里已不需要，
但 framework schema、t_connection、t_export_mapping 仍是出湖的前提。
"""
from __future__ import annotations

import re
from pathlib import Path

OUT = Path(__file__).resolve().parents[2]
PROJ = OUT / "old2"
SRC = OUT / "old/01-bronze-ddl"

DST = PROJ / "01-framework-ddl"
DST.mkdir(parents=True, exist_ok=True)

# ---- 1) create-schema：删掉只服务入湖的两张表（水位/漂移对账）
src = (SRC / "00-create-schema.sql").read_text(encoding="utf-8")
block = re.compile(r"CREATE TABLE IF NOT EXISTS framework\.(\w+)\s*\(.*?\)\s*USING DELTA[^;]*;",
                   re.S)
kept, dropped = [], []
for m in block.finditer(src):
    name = m.group(1)
    if name in ("control_t_ingestion_state", "audit_bronze_schema_drift",
                "audit_bronze_reconcile", "t_table_mapping"):
        dropped.append(name)
        # 连同上方的注释行一起去掉
        start = m.start()
        pre = src.rfind("\n\n", 0, start)
        if pre > 0 and pre > start - 400:
            start = pre + 1
        kept.append((start, m.end(), ""))
    else:
        kept.append((m.start(), m.end(), m.group(0)))

out = src
for start, end, rep in sorted(kept, key=lambda x: -x[0]):
    out = out[:start] + rep + out[end:]

# 去掉残留的空注释段
out = re.sub(r"\n(--[^\n]*\n)+(\s*\n)+(?=CREATE|\Z)", "\n", out)
out = re.sub(r"\n{3,}", "\n\n", out)
out = ("-- old2：只保留出湖所需的 framework 对象（入湖相关表已随入湖层移除）\n"
       "-- 幂等，可重复执行\n\n" + out.split("\n\n", 1)[-1].lstrip())
(DST / "00-create-schema.sql").write_text(out, encoding="utf-8")
print(f"  00-create-schema.sql：移除 {dropped}")

# ---- 2) 连接种子
(DST / "01-seed-connection.sql").write_text(
    (SRC / "01-seed-connection.sql").read_text(encoding="utf-8"), encoding="utf-8")
print("  01-seed-connection.sql：已复制（6 行 SIT 连接）")

# ---- 3) 校验剩下哪些 framework 表
left = re.findall(r"CREATE TABLE IF NOT EXISTS framework\.(\w+)", out)
print(f"  保留 framework 表: {left}")
print(f"  写出目录: {DST}")