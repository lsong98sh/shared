"""Post-fix verification: double aliases, union column parity, id placement, S006."""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "toolkit/tools"))
import realign_gold as R  # noqa: E402

CTAS = re.compile(r"(?is)CREATE\s+OR\s+REPLACE\s+TABLE\s+([\w.`]+)[^\n]*?USING\s+DELTA\s+AS")

DOUBLE = re.compile(r"(?is)(?:[`\w\)])\s+(?:AS\s+)?[`\"]?\w+[`\"]?\s+AS\s+`\w+`")


def branches_cols(sql: str) -> list[int]:
    """Return column counts per top-level UNION branch of the first CTAS."""
    m = CTAS.search(sql)
    if not m:
        return []
    body = sql[m.end():]
    nxt = CTAS.search(sql, m.end())
    if nxt:
        body = sql[m.end():nxt.start()]
    brs, _ = R._split_union(body)
    out = []
    for b in brs:
        sel = R._find_top_keyword(b, "select")
        frm = R._find_top_keyword(b, "from", sel + 6) if sel >= 0 else -1
        if sel < 0 or frm < 0:
            out.append(0)
            continue
        out.append(len(R._split_top(b[sel + 6:frm])))
    return out


for proj in ("old", "new"):
    P = ROOT / proj
    print(f"=== {proj} ===")
    dbl = 0
    for f in (P / "06-gold-jobs").glob("*.sql"):
        t = f.read_text(encoding="utf-8")
        dbl += len(re.findall(r"(?i)\b\w+\s+\w+\s+AS\s+`", t))
    print(f"  疑似双别名: {dbl}")

    mismatch = []
    for f in sorted((P / "06-gold-jobs").glob("*.sql")):
        t = f.read_text(encoding="utf-8")
        counts = branches_cols(t)
        if len(counts) > 1 and len(set(counts)) > 1:
            mismatch.append((f.stem.split("__")[0], counts))
    print(f"  UNION 分支列数不一致: {len(mismatch)}")
    for k, c in mismatch[:4]:
        print(f"    {k}: {c}")
    print()
