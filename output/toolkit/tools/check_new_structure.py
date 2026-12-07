"""Structural checks for the new project: paren balance, hazards, template leftovers."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
P = ROOT / "new"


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
            if d < 0:
                return d
    return d


bad = []
for d in ("04-silver-jobs", "06-gold-jobs"):
    for f in sorted((P / d).glob("*.sql")):
        t = f.read_text(encoding="utf-8")
        body = "\n".join(l for l in t.splitlines() if not l.strip().startswith("--"))
        if balance(body) != 0:
            bad.append((f.stem.split("__")[0], balance(body)))
print("括号不平衡:", bad if bad else "无")

CHECKS = {
    "collect_list 双参": r"collect_list\s*\(\s*'",
    "单参 replace": r"\breplace\s*\(\s*[^,()]+\)",
    "单参 coalesce": r"\bcoalesce\s*\(\s*[^,()]+\s*\)\s*(?:<>|!=|is)",
    "空 case when": r"(?i)\bcase\s+when\s+then\b",
    "select 后逗号": r"(?i)\bselect\s*,",
    "连续逗号": r",\s*,",
    "@@ 占位": r"@@\w+@@",
    "DataWorks 变量": r"\$\{",
}
for label, pat in CHECKS.items():
    rx = re.compile(pat)
    n = 0
    for d in ("04-silver-jobs", "06-gold-jobs", "08-export-jobs"):
        for f in (P / d).rglob("*"):
            if f.suffix in (".sql", ".py") and not f.name.endswith(".source.py"):
                n += len(rx.findall(f.read_text(encoding="utf-8", errors="replace")))
    print(f"  {label:18s}: {n}")
