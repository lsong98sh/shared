"""重做 framework DDL：显式保留 schema + t_connection + t_export_mapping。"""
from __future__ import annotations

import re
from pathlib import Path

OUT = Path(__file__).resolve().parents[2]
PROJ = OUT / "old2"
SRC = OUT / "old/01-bronze-ddl/00-create-schema.sql"
DST = PROJ / "01-framework-ddl"

src = SRC.read_text(encoding="utf-8")
block = re.compile(
    r"CREATE TABLE IF NOT EXISTS framework\.(\w+)\s*\(.*?\)\s*USING DELTA[^;]*;", re.S)

want = ["t_connection", "t_export_mapping"]
bodies = {}
for m in block.finditer(src):
    if m.group(1) in want:
        bodies[m.group(1)] = m.group(0)

missing = [w for w in want if w not in bodies]
if missing:
    raise SystemExit(f"源文件里缺 {missing}")

out = [
    "-- old2：只保留出湖所需的 framework 对象（入湖相关表已随入湖层移除）",
    "-- 幂等，可重复执行",
    "",
    "CREATE SCHEMA IF NOT EXISTS bme;",
    "CREATE SCHEMA IF NOT EXISTS parms;",
    "CREATE SCHEMA IF NOT EXISTS framework;  -- 连接配置 / 出湖映射",
    "",
]
# 连表定义连同其上方注释一起搬过来
for name in want:
    body = bodies[name]
    idx = src.find(body)
    pre = src.rfind("\n\n", 0, idx)
    comment = src[pre + 2:idx].strip() if pre >= 0 else ""
    if comment.startswith("--"):
        out.append(comment)
    out.append(body)
    out.append("")

(DST.mkdir(parents=True, exist_ok=True))
(DST / "00-create-schema.sql").write_text("\n".join(out), encoding="utf-8")

txt = (DST / "00-create-schema.sql").read_text(encoding="utf-8")
print("schema:", re.findall(r"CREATE SCHEMA IF NOT EXISTS (\w+)", txt))
print("表:", re.findall(r"CREATE TABLE IF NOT EXISTS framework\.(\w+)", txt))
print(f"行数 {len(txt.splitlines())}")