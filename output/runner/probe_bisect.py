"""Bisect the failing S023 statement to find the offending token."""
import sys
from pathlib import Path

import sqlglot

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "runner"))
from sqlcheck import statements, strip_comments

f = ROOT / "old/06-gold-jobs/S023__pams_reports_attractions_sales_3.2.sql"
t = f.read_text(encoding="utf-8", errors="replace")

stmts = [strip_comments(s) for s in statements(t)]
stmts = [s for s in stmts if s]
print(f"语句数 {len(stmts)}")

target = stmts[0]
print(f"长度 {len(target)}")

# 逐行加，找到第一次失败
lines = target.splitlines()
lo = 1
for n in range(2, len(lines) + 1):
    chunk = "\n".join(lines[:n])
    # 补一个占位 FROM，避免预览时必然缺 FROM
    try:
        sqlglot.parse_one(chunk, read="spark")
    except Exception as exc:                      # noqa: BLE001
        msg = str(exc).split("\n")[0][:120]
        if "Expecting" in msg or "unsupported" in msg or "Cannot convert" in msg:
            print(f"  首个失败在加第 {n} 行后")
            print(f"    该行: {lines[n-1][:160]}")
            print(f"    错误: {msg}")
            print(f"    上一行: {lines[n-2][:160]}")
            break
else:
    print("  全解析通过")