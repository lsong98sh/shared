"""Dive into the two sqlglot failure kinds."""
import re
import sqlglot
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
f = ROOT / "old/06-gold-jobs/S023__pams_reports_attractions_sales_3.2.sql"
t = f.read_text(encoding="utf-8", errors="replace")

# 取第一个 CREATE ... AS 之后到语句结束
import sys
sys.path.insert(0, str(ROOT / "runner"))
from sqlcheck import statements, strip_comments

for i, raw in enumerate(statements(t)):
    sql = strip_comments(raw)
    if not sql:
        continue
    try:
        p = sqlglot.parse_one(sql, read="spark")
        print(f"#{i}: OK  {len(sql)} 字")
    except Exception as e:
        print(f"#{i}: {type(e).__name__}: {e}")
        print(f"   前 200: {sql[:200]}")
        # 定位出错位置
        for n in range(10, len(sql), 200):
            try:
                sqlglot.parse_one(sql[:n], read="spark")
            except Exception:
                pass
        break