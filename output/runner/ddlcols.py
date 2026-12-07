"""从 01-bronze-ddl 读表名 -> 列清单，供假会话做列集比对。"""
from __future__ import annotations

import re
from pathlib import Path

DDL = re.compile(
    r"(?is)CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+[\w.`]*?`?(\w+)`?\s*\((.*?)\)\s*USING\s+DELTA")


GOLD = re.compile(r"(?is)CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+`?[\w.`]*?`?(\w+)`?\s*\((.*?)\)\s*(?:ENGINE|;)")
EXPORT = re.compile(r"(?is)CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+`[\w]+`\.`(\w+)`\s*\((.*?)\)\s*ENGINE")


def load(project: Path) -> dict[str, list[str]]:
    out: dict[str, list[str]] = {}
    for sub, pat in (("01-bronze-ddl", DDL), ("05-gold-ddl", GOLD), ("07-export-ddl", EXPORT)):
        d = project / sub
        if d.exists():
            _scan(d, pat, out)
    return out


def _scan(d: Path, pat, out: dict[str, list[str]]) -> None:
    for f in d.rglob("*.sql"):
        t = f.read_text(encoding="utf-8", errors="replace")
        for m in pat.finditer(t):
            cols = []
            for line in m.group(2).splitlines():
                mm = re.match(r"\s*`(\w+)`\s", line)
                if mm and not mm.group(1).startswith("_"):
                    cols.append(mm.group(1))
            if cols:
                out[m.group(1).lower()] = cols
    return out