"""Confirm the remaining '100031' occurrences are only in header comments."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PROJ = ROOT / "old"

bad = 0
total = 0
for d in ("04-silver-jobs", "06-gold-jobs"):
    for f in sorted((PROJ / d).glob("*.sql")):
        lines = f.read_text(encoding="utf-8").splitlines()
        for i, line in enumerate(lines, 1):
            for _ in re.finditer(r"'100031'", line):
                total += 1
                if not line.strip().startswith("--"):
                    bad += 1
                    print(f"NOT COMMENT {f.name}:{i} {line.strip()[:90]}")
print(f"total '100031' occurrences: {total}, non-comment: {bad}")