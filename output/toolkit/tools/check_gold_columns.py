"""Check gold CTAS output column names against the report contract."""
from __future__ import annotations

import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "toolkit/tools"))
import realign_gold as R  # noqa: E402

contract = R.load_contract(ROOT / "toolkit/contracts/report-contract.json")
CTAS = re.compile(r"(?is)CREATE\s+OR\s+REPLACE\s+TABLE\s+([\w.]+)[^\n]*?USING\s+DELTA\s+AS")


def projection_columns(sql: str, start: int) -> list[str]:
    sel = R._find_top_keyword(sql, "select", start)
    frm = R._find_top_keyword(sql, "from", sel + 6)
    proj = sql[sel + 6:frm]
    items = R._split_top(proj)
    out = []
    for it in items:
        m = R._ALIAS.match(it.strip())
        if m:
            out.append(R._strip_quotes(m.group(2)).lower())
        else:
            out.append("<无别名>")
    return out


for proj in ("old", "new"):
    P = ROOT / proj
    print(f"=== {proj} ===")
    rows = list(csv.DictReader((P / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    gold_tables = {r["lakehouse_table"].lower() for r in rows if r["layer"] == "gold"}
    seen = set()
    for f in sorted((P / "06-gold-jobs").glob("*.sql")):
        t = f.read_text(encoding="utf-8")
        for m in CTAS.finditer(t):
            tbl = m.group(1).split(".")[-1].lower()
            if tbl not in gold_tables or tbl in seen:
                continue
            seen.add(tbl)
            cols = projection_columns(t, m.end())
            want = contract.get(R.contract_key(tbl), [])
            missing = [c for c in want if c.lower() not in set(cols)]
            ok = not missing
            mark = "OK " if ok else "!! "
            print(f"  {mark}{tbl:56s} 产出 {len(cols):3d} / 契约 {len(want):3d}")
            if not ok and want:
                bad = [(i, a, None) for i, a in enumerate(missing[:3])]
                for i, a, b in bad:
                    print(f"       #{i+1} 契约={a} 实际={b}")
    print(f"  覆盖 {len(seen)}/{len(gold_tables)} 张 gold 表")
    print()
