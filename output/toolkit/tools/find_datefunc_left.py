"""Locate residual to_char/dateadd occurrences."""
from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PAT = re.compile(r"(?i)\b(to_char|dateadd)\s*\(")

for proj in ("old", "new"):
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in sorted((ROOT / proj / d).glob("*.sql")):
            t = f.read_text(encoding="utf-8")
            for m in PAT.finditer(t):
                line = t[:m.start()].count("\n") + 1
                s = max(0, m.start() - 70)
                snippet = t[s:m.end() + 50].replace("\n", " ")[-110:]
                print(f"  {proj}/{f.stem.split('__')[0]} L{line}: ...{snippet}")
