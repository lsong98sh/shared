"""Final consolidated verification for both projects."""
from __future__ import annotations

import json
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PY = sys.executable
TOOLS = ROOT / "toolkit/tools"


def run(args: list[str]) -> str:
    return subprocess.run([PY, *args], cwd=TOOLS, capture_output=True, text=True,
                          encoding="utf-8", errors="replace").stdout


print("=== 1. 双别名（真实模式 end <alias> AS / ) <alias> AS） ===")
pat = re.compile(r"(?i)(?:\bend|\))\s+\w+\s+AS\s+`")
for proj in ("old", "new"):
    n = 0
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (ROOT / proj / d).glob("*.sql"):
            n += len(pat.findall(f.read_text(encoding="utf-8")))
    print(f"  {proj}: {n}")

print("\n=== 2. gold 列 vs 契约 ===")
out = run(["check_gold_columns.py"])
for line in out.splitlines():
    if "覆盖" in line or "!!" in line:
        print("  " + line.strip())

print("\n=== 3. UNION 分支列数 ===")
out = run(["verify_gold_union.py"])
for line in out.splitlines():
    if "UNION" in line:
        print("  " + line.strip())

print("\n=== 4. 列数不匹配（跳过）===")
n = 0
for proj in ("old", "new"):
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (ROOT / proj / d).glob("*.sql"):
            n += len(re.findall(r"列数不匹配 \d+ vs \d+，跳过", f.read_text(encoding="utf-8")))
print(f"  合计 {n} 处（已记录在文件头，未强行补列）")

print("\n=== 5. 列名对齐生效数 ===")
for proj in ("old", "new"):
    n = 0
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (ROOT / proj / d).glob("*.sql"):
            t = f.read_text(encoding="utf-8")
            m = re.search(r"-- 列名对齐 : (.+)", t)
            if m:
                n += m.group(1).count(";") + 1
    print(f"  {proj}: {n} 张表已对齐")

print("\n=== 6. 规模 ===")
for proj in ("old", "new"):
    import csv
    mp = list(csv.DictReader((ROOT / proj / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    print(f"  {proj}: mapping {len(mp)}", dict(Counter(r["layer"] for r in mp)))
