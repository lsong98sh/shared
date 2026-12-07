"""Dump every UNION ALL occurrence in S025 with surrounding text."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
t = next((ROOT / "old/06-gold-jobs").glob("S025__*.sql")).read_text(encoding="utf-8")

for m in re.finditer(r"(?i)\bunion\s+all\b", t):
    line = t[:m.start()].count("\n") + 1
    s = max(0, m.start() - 100)
    e = min(len(t), m.start() + 140)
    snip = t[s:e].replace("\n", " ")[-200:]
    print(f"L{line}: ...{snip}")
    print()