"""Quantify leftovers in the new project's generated SQL: ${var}, PARTITIONED BY, ds."""
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
P = ROOT / "new"

VAR = re.compile(r"\$\{([A-Za-z_]\w*)\}")
PART = re.compile(r"(?i)PARTITIONED\s+BY")
DS = re.compile(r"(?i)(?<![\w.])ds(?![\w])")

for d in ("04-silver-jobs", "06-gold-jobs"):
    for f in sorted((P / d).glob("*.sql")):
        t = f.read_text(encoding="utf-8")
        body = "\n".join(l for l in t.splitlines() if not l.strip().startswith("--"))
        v = VAR.findall(body)
        p = len(PART.findall(body))
        ds = len(DS.findall(body))
        if v or p or ds:
            print(f"{f.stem.split('__')[0]:6s} var={dict(Counter(v))}  partition={p}  ds={ds}")

print("\n=== 变量种类 ===")
c = Counter()
for d in ("04-silver-jobs", "06-gold-jobs"):
    for f in (P / d).glob("*.sql"):
        c.update(VAR.findall(f.read_text(encoding="utf-8")))
print(dict(c))

print("\n=== PARTITIONED BY 样例 ===")
for f in (P / "04-silver-jobs").glob("S007__*.sql"):
    t = f.read_text(encoding="utf-8")
    for m in re.finditer(r"(?is)CREATE TABLE[\s\S]{0,600}?PARTITIONED BY[^;]*;", t):
        print("  ", " ".join(m.group(0).split())[:220])
        break
