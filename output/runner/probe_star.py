"""DataWorks 基线里有没有 select * / alias.*？

两个来源：
  old -> toolkit/_baseline/prd_dataworks/*.sql
  new -> dataworks-new 的 workflow.xml 节点源码（_parse/code/*.txt）
"""
from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

PAT = re.compile(r"(?i)\b(select\s+\*|(\w+)\.\*)")


def scan_dir(d: Path, label: str) -> None:
    if not d.exists():
        print(f"  {label}: 目录不存在")
        return
    hits, files = [], 0
    for f in sorted(d.rglob("*")):
        if f.suffix not in (".sql", ".txt"):
            continue
        t = f.read_text(encoding="utf-8", errors="replace")
        ms = list(PAT.finditer(t))
        if ms:
            files += 1
            for m in ms[:6]:
                line = t[:m.start()].count("\n") + 1
                s = max(0, m.start() - 60)
                snip = t[s:m.end() + 50].replace("\n", " ")[-100:]
                hits.append((f.name, line, m.group(0), snip))
    print(f"  {label}: {len(hits)} 处，涉及 {files} 个文件")
    for name, line, kw, snip in hits[:12]:
        print(f"    {name} L{line} [{kw}]: ...{snip}")


print("=== old: 旧 DataWorks 基线 ===")
scan_dir(ROOT / "toolkit/_baseline/prd_dataworks", "prd_dataworks")

print("\n=== new: SAP 版 DataWorks 节点源码 ===")
scan_dir(ROOT / "new/_parse/code", "workflow code")

print("\n=== 我们生成的产物 ===")
for proj in ("old", "new"):
    n = 0
    where = []
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (ROOT / proj / d).glob("*.sql"):
            t = f.read_text(encoding="utf-8", errors="replace")
            c = len(PAT.findall(t))
            if c:
                n += c
                where.append((f.stem.split("__")[0], c))
    print(f"  {proj}: {n} 处 {where[:6]}")