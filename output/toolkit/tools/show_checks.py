"""逐工程列出静态校验结果（old = 旧 DataWorks，new = 新 SAP 版）。"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TOOLS = ROOT / "toolkit/tools"
PY = sys.executable


def run(script: str, *args: str) -> str:
    r = subprocess.run([PY, script, *args], cwd=TOOLS, capture_output=True,
                       text=True, encoding="utf-8", errors="replace")
    return (r.stdout or "") + (r.stderr or "")


CHECKS = [
    ("check_project", ["{p}"], "DDL 静态校验"),
    ("check_complete", ["{p}"], "各层文件数对账"),
    ("check_review2", [], "已知缺陷模式"),
    ("check_expr_corruption", [], "表达式腐败"),
    ("check_100031", [], "ds=100031 残留"),
    ("check_new_structure", [], "括号/结构"),
]

for proj in ("old", "new"):
    print(f"===== {proj} =====")
    for script, args, label in CHECKS:
        out = run(f"{script}.py", *[a.format(p=proj) for a in args])
        keep = [l for l in out.splitlines()
                if l.strip() and ("problem" in l.lower() or "complete" in l.lower()
                                  or "BAD" in l or "[OK" in l or "[BAD" in l
                                  or "不平衡" in l or "总数" in l or "occurrences" in l)]
        print(f"  {label:16s}: " + (" | ".join(k.strip()[:90] for k in keep[-2:]) or "（无异常输出）"))
    print()
