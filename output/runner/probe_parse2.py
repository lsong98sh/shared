"""Show the exact broken line for the new S012 statement."""
import sys
from pathlib import Path

import sqlglot
from sqlglot.errors import ParseError

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "runner"))
from sqlcheck import statements, strip_comments

f = ROOT / "new/04-silver-jobs/S012__pams_reports_attractions_sales_3.2.sql"
t = f.read_text(encoding="utf-8", errors="replace")
stmts = [strip_comments(s) for s in statements(t) if strip_comments(s)]

for i, s in enumerate(stmts):
    try:
        sqlglot.parse_one(s, read="databricks")
        print(f"#{i} OK")
    except ParseError as e:
        print(f"#{i} ParseError")
        for err in (e.errors or [])[:1]:
            ln = err.get("line", 0) or 0
            lines = s.splitlines()
            print(f"  line {ln} col {err.get('col')}: {err.get('description','')[:80]}")
            for k in range(max(0, ln - 3), min(len(lines), ln + 1)):
                mark = ">>" if k == ln - 1 else "  "
                print(f"  {mark} L{k+1}: {lines[k][:160]}")
        break