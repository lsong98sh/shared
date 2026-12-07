"""Self-verification for dataworks-new-msfabric."""
from __future__ import annotations

import csv
import json
import py_compile
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
P = ROOT / "dataworks-new-msfabric"

mp = list(csv.DictReader((P / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
print("mapping:", len(mp), dict(Counter(r["layer"] for r in mp)))
print("作业数:", len({r["job"] for r in mp}))

# 环境串
leak = [r["lakehouse_table"] for r in mp if re.search(r"(^|_)(sit|uat|prd)(_|$)", r["lakehouse_table"], re.I)]
print("表名含环境串:", len(leak))

# py / ipynb
n_py = bad_py = 0
for f in P.rglob("*.py"):
    n_py += 1
    try:
        py_compile.compile(str(f), doraise=True, cfile=str(f) + ".pyc")
    except Exception as e:
        bad_py += 1
        print("  py FAIL", f.name, str(e)[:70])
for f in P.rglob("*.pyc"):
    f.unlink()
bad_nb = 0
for f in P.rglob("*.ipynb"):
    try:
        json.loads(f.read_text(encoding="utf-8"))
    except Exception:
        bad_nb += 1
print(f"py {n_py} bad {bad_py}; ipynb bad {bad_nb}")

# 悬空表
TGT = re.compile(r"(?im)^\s*(?:CREATE\s+OR\s+REPLACE\s+TABLE|INSERT\s+INTO|MERGE\s+INTO|CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS)\s+([\w.]+)")
REF = re.compile(r"(?i)\b(parms|bme)\.([a-z0-9_]+)")
refs = json.loads((P / "contracts/reference-tables.json").read_text(encoding="utf-8"))
produced = {r["lakehouse_table"].lower() for r in mp} | {t["table"].lower() for t in refs["tables"]}
reads = set()
for d in ("04-silver-jobs", "06-gold-jobs"):
    for f in (P / d).glob("*.sql"):
        t = f.read_text(encoding="utf-8")
        for m in TGT.finditer(t):
            produced.add(m.group(1).split(".")[-1].lower())
        reads |= {m.group(2).lower() for m in REF.finditer(t)}

# 模板里声明的输出（PyODPS 转换后的作业）
for _tpl in (ROOT / "task-ms-fabric/templates").glob("*.py"):
    for _m in re.finditer(r'(?m)^OUT_\w+\s*=\s*"([\w.]+)"', _tpl.read_text(encoding="utf-8")):
        produced.add(_m.group(1).split(".")[-1].lower())

dangling = sorted(reads - produced)
print("悬空表:", len(dangling), dangling[:8])

# 残留
for pat, label in ((r"\$\{", "DataWorks 变量"),
                   (r"(?i)PARTITIONED\s+BY", "PARTITIONED BY"),
                   (r"(?i)\bON\s+AND\b", "ON AND"),
                   (r"@@\w+@@", "占位符"),
                   (r"(?i)rws_pams_report_uat\.", "项目前缀")):
    rx = re.compile(pat)
    n = 0
    for d in ("04-silver-jobs", "06-gold-jobs", "08-export-jobs"):
        for f in (P / d).rglob("*"):
            if f.suffix in (".sql", ".py") and not f.name.endswith(".source.py"):
                n += len(rx.findall(f.read_text(encoding="utf-8")))
    print(f"  {label:14s}: {n}")

# 编排
pls = sorted(x.stem for x in (P / "09-orchestration/pipelines").glob("*.json"))
print("pipeline:", len(pls),
      "P1=%d P2=%d P3=%d master=%d" % (sum(x.startswith("pl_P1") for x in pls),
                                        sum(x.startswith("pl_P2") for x in pls),
                                        sum(x.startswith("pl_P3") for x in pls),
                                        sum(x == "pl_pams_daily_master" for x in pls)))
print("trigger:", len(list((P / "09-orchestration/triggers").glob("*.json"))))
print("notebook:", len(list(P.rglob("*.ipynb"))))
