"""Parse the full S023 statement and report exact error position."""
import sys
from pathlib import Path

import sqlglot
from sqlglot.errors import ParseError

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "runner"))
from sqlcheck import statements, strip_comments

f = ROOT / "old/06-gold-jobs/S023__pams_reports_attractions_sales_3.2.sql"
t = f.read_text(encoding="utf-8", errors="replace")
stmts = [strip_comments(s) for s in statements(t) if strip_comments(s)]

for dialect in ("spark", "databricks"):
    print(f"=== {dialect} ===")
    for i, s in enumerate(stmts):
        try:
            sqlglot.parse_one(s, read=dialect)
            print(f"  #{i} OK")
        except ParseError as e:
            lines = s.splitlines()
            print(f"  #{i} ParseError: {str(e).split(chr(10))[0][:120]}")
            for err in (e.errors or [])[:2]:
                ln = err.get("line", 0) or 0
                print(f"     line {ln} col {err.get('col')}: {err.get('description','')[:100]}")
                if 0 < ln <= len(lines):
                    print(f"     文本: {lines[ln-1][:150]}")
        except Exception as e:                    # noqa: BLE001
            print(f"  #{i} {type(e).__name__}: {str(e)[:120]}")
            # 找是否有空反引号
            if "``" in s:
                j = s.find("``")
                print(f"     空反引号在: ...{s[max(0,j-60):j+20]!r}")