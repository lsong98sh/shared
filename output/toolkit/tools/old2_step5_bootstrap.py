"""old2 第 5 步：清理 bootstrap 里的入湖专用对象，并同步文档。

INIT_00 里保留：bme/parms/framework schema、t_connection、t_export_mapping + 连接种子
移除：control_t_ingestion_state、audit_bronze_schema_drift、t_table_mapping
"""
from __future__ import annotations

import json
import re
from pathlib import Path

OUT = Path(__file__).resolve().parents[2]
PROJ = OUT / "old2"


def drop_blocks(text: str, names: list[str]) -> tuple[str, list[str]]:
    removed = []
    for nm in names:
        pat = re.compile(
            rf"\n*CREATE TABLE IF NOT EXISTS framework\.{nm}\s*\(.*?\)\s*USING DELTA[^;]*;", re.S)
        new, k = pat.subn("", text)
        if k:
            removed.append(nm)
            text = new
    return text, removed


for name in ("INIT_00_create_schema_and_seed.py", "INIT_00_create_schema_and_seed.ipynb"):
    f = PROJ / "00-bootstrap" / name
    if not f.exists():
        continue
    if f.suffix == ".ipynb":
        nb = json.loads(f.read_text(encoding="utf-8"))
        joined = "\n".join("".join(c["source"]) for c in nb["cells"])
        new, removed = drop_blocks(joined, ["control_t_ingestion_state",
                                            "audit_bronze_schema_drift",
                                            "t_table_mapping"])
        if removed:
            # 逐 cell 重写：把含被删块语句的 cell 用新文本替换整块
            src = "\n\n".join("".join(c["source"]) for c in nb["cells"]
                              if c["cell_type"] == "code")
            nb["cells"] = [c for c in nb["cells"] if c["cell_type"] == "markdown"] + \
                          [{"cell_type": "code", "metadata": {}, "outputs": [],
                            "execution_count": None,
                            "source": new.splitlines(keepends=True)}]
            f.write_text(json.dumps(nb, ensure_ascii=False, indent=1), encoding="utf-8")
            print(f"  {name}: 移除 {removed}")
        continue

    t = f.read_text(encoding="utf-8")
    new, removed = drop_blocks(t, ["control_t_ingestion_state",
                                    "audit_bronze_schema_drift",
                                    "t_table_mapping"])
    # 种子里的 t_table_mapping 语句
    new = re.sub(r"\n*DELETE FROM framework\.t_table_mapping;", "", new)
    new = re.sub(r"\n*INSERT INTO framework\.t_table_mapping[^\n]*\n", "\n", new)
    new = re.sub(r"\n{3,}", "\n\n", new)
    f.write_text(new, encoding="utf-8")
    print(f"  {name}: 移除 {removed}，并清掉 t_table_mapping 种子")

# 校验
p = PROJ / "00-bootstrap/INIT_00_create_schema_and_seed.py"
t = p.read_text(encoding="utf-8")
print("  保留 framework 表:", re.findall(r"CREATE TABLE IF NOT EXISTS framework\.(\w+)", t))
print("  仍有 t_table_mapping:", "t_table_mapping" in t)
print("  仍有 control_t_ingestion_state:", "control_t_ingestion_state" in t)