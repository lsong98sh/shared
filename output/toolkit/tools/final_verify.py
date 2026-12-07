"""Final self-verification for both projects: counts, naming, compile, json."""
from __future__ import annotations

import csv
import json
import py_compile
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PROJECTS = {"legacy": ROOT / "old", "sap": ROOT / "old"}
REF = json.loads((ROOT / "toolkit/contracts/reference-tables.json").read_text(encoding="utf-8"))
REF_TABLES = {t["table"] for t in REF["tables"]}


def check(name: str, proj: Path) -> dict:
    mp = list(csv.DictReader((proj / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    layers = Counter(r["layer"] for r in mp)
    jobs = {r["key"]: r["job"] for r in mp}

    files = {p.suffix: 0 for p in proj.rglob("*") if p.is_file()}
    for p in proj.rglob("*"):
        if p.is_file():
            files[p.suffix] = files.get(p.suffix, 0) + 1

    bad_py, n_py = [], 0
    for p in proj.rglob("*.py"):
        n_py += 1
        try:
            py_compile.compile(str(p), doraise=True, cfile=str(p) + ".pyc")
        except Exception as e:
            bad_py.append((p.name, str(e)[:80]))
    for p in proj.rglob("*.pyc"):
        p.unlink()

    bad_nb = []
    for p in proj.rglob("*.ipynb"):
        try:
            json.loads(p.read_text(encoding="utf-8"))
        except Exception as e:
            bad_nb.append(p.name)

    # environment leakage in table names
    leak = [r["lakehouse_table"] for r in mp
            if re.search(r"(^|_)(sit|uat|prd)(_|$)", r["lakehouse_table"], re.I)]

    # dangling reads
    TGT = re.compile(r"(?im)^\s*(?:CREATE\s+OR\s+REPLACE\s+TABLE|INSERT\s+INTO|MERGE\s+INTO|CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS)\s+([\w.]+)")
    REFS = re.compile(r"(?i)\b(parms|bme)\.([a-z0-9_]+)")
    produced = {r["lakehouse_table"].lower() for r in mp} | {t.lower() for t in REF_TABLES}
    reads = set()
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (proj / d).glob("*.sql"):
            t = f.read_text(encoding="utf-8")
            for m in TGT.finditer(t):
                produced.add(m.group(1).split(".")[-1].lower())
            reads |= {m.group(2).lower() for m in REFS.finditer(t)}
    for p in (ROOT / "toolkit/templates").glob("*.py"):
        for m in re.finditer(r'(?m)^OUT_\w+\s*=\s*"([\w.]+)"', p.read_text(encoding="utf-8")):
            produced.add(m.group(1).split(".")[-1].lower())
    dangling = sorted(reads - produced)

    # pipeline phases
    pls = sorted(p.stem for p in (proj / "09-orchestration/pipelines").glob("*.json"))
    p1 = [x for x in pls if x.startswith("pl_P1_")]
    p2 = [x for x in pls if x.startswith("pl_P2_")]
    p3 = [x for x in pls if x.startswith("pl_P3_")]
    master = [x for x in pls if x == "pl_pams_daily_master"]
    trig = list((proj / "09-orchestration/triggers").glob("*.json"))

    return {
        "project": name,
        "rows": len(mp),
        "layers": dict(layers),
        "jobs": len(set(jobs.values())),
        "files": {k: v for k, v in sorted(files.items()) if k in (".sql", ".py", ".ipynb", ".json", ".md", ".csv")},
        "py_ok": n_py - len(bad_py),
        "py_bad": bad_py,
        "nb_bad": bad_nb,
        "env_leak": leak,
        "dangling": dangling,
        "pipelines": {"P1": len(p1), "P2": len(p2), "P3": len(p3), "master": len(master), "total": len(pls)},
        "triggers": len(trig),
    }


out = [check(n, p) for n, p in PROJECTS.items()]
print(json.dumps(out, ensure_ascii=False, indent=1))
(ROOT / "toolkit/contracts/final-verification.json").write_text(
    json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")