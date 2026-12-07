"""Scan for the specific expression-level corruptions reported in pass 2."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PROJ = ROOT / "old"

PATS = {
    "NULLIF 单参": r"\bnullif\s*\(\s*[^,()]+\)",
    "concat 首参就是 end": r"(?i)concat\s*\(\s*end\s*[,)]",
    "concat 单参": r"\bconcat\s*\(\s*[^,()]+\s*\)",
    "where 丢失（from 后直接列名）": r"(?i)\bfrom\s+[\w.]+\s+[a-z_]\w*\s+not\s+in\b",
}

for label, pat in PATS.items():
    rx = re.compile(pat)
    hits = []
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in sorted((PROJ / d).glob("*.sql")):
            t = f.read_text(encoding="utf-8")
            body = "\n".join(l for l in t.splitlines() if not l.strip().startswith("--"))
            n = len(rx.findall(body))
            if n:
                hits.append((f.stem.split("__")[0], n))
    total = sum(n for _, n in hits)
    flag = "OK " if total == 0 else "BAD"
    print(f"  [{flag}] {label:28s} {total:4d} 处 {sorted(set(k for k, _ in hits))[:8]}")

# 逐个看 NULLIF / concat 单参 的实际形态
print("\n== 样例 ==")
shown = 0
for d in ("04-silver-jobs", "06-gold-jobs"):
    for f in sorted((PROJ / d).glob("*.sql")):
        t = f.read_text(encoding="utf-8")
        for m in re.finditer(r"(?i)\bnullif\s*\([^()]*\)", t):
            print(f"  {f.stem.split('__')[0]:6s} {m.group(0)[:80]}")
            shown += 1
            if shown >= 5:
                break
        if shown >= 5:
            break
    if shown >= 5:
        break