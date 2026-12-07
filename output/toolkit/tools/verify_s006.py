"""Verify decode_json schemas now match the DataWorks DDL (14 / 12 columns)."""
import re
from pathlib import Path

p = Path(__file__).resolve().parents[2] / "toolkit/templates/S006__decode_json.py"
t = p.read_text(encoding="utf-8")

for name in ("PKG_SCHEMA", "VALID_SCHEMA"):
    m = re.search(name + r' = """(.*?)"""', t, re.S)
    cols = [x.strip() for x in m.group(1).splitlines() if x.strip()]
    print(f"{name}: {len(cols)} 列 -> {cols[-3:]}")

# 生成物
for proj, key in (("old", "S006"), ("new", "S020")):
    f = Path(__file__).resolve().parents[2] / f"{proj}/04-silver-jobs/{key}__decode_json.py"
    if f.exists():
        txt = f.read_text(encoding="utf-8")
        print(f"{proj}/{key}: bar_code={txt.count('bar_code')} unit_tax={txt.count('unit_tax_amount')}")
