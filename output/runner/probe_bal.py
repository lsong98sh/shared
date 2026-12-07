"""Check paren balance of the new S012 statement and dump the CTE heads."""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "runner"))
from sqlcheck import statements, strip_comments

f = ROOT / "new/04-silver-jobs/S012__pams_reports_attractions_sales_3.2.sql"
t = f.read_text(encoding="utf-8", errors="replace")
stmts = [strip_comments(s) for s in statements(t) if strip_comments(s)]


def balance(s: str) -> int:
    d, q = 0, None
    for ch in s:
        if q:
            if ch == q:
                q = None
            continue
        if ch in "'\"":
            q = ch
        elif ch == "(":
            d += 1
        elif ch == ")":
            d -= 1
    return d


for i, s in enumerate(stmts):
    print(f"#{i}: 长度 {len(s)}，括号差 {balance(s)}")
    # 列出 CTE 名
    import re
    print("   CTE:", re.findall(r"(?i)(\w+)\s+as\s*\(", s)[:10])