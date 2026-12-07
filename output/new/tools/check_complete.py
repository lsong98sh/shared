"""Final completeness check for a generated project."""
import csv
import json
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def main() -> int:
    proj = ROOT / (sys.argv[1] if len(sys.argv) > 1 else "task-ms-fabric-legacy")
    mp = list(csv.DictReader((proj / "10-mapping" / "mapping.csv").open(encoding="utf-8-sig")))
    want = Counter(r["layer"] for r in mp)
    jobs = {layer: {r["job"] for r in mp if r["layer"] == layer} for layer in want}

    print(f"project: {proj.name}")
    print(f"mapping: {len(mp)} rows  rows={dict(want)}  distinct jobs={ {k: len(v) for k, v in jobs.items()} }")
    print()

    # (dir, pattern, expected count, what it counts)
    LAYOUT = [
        ("01-bronze-ddl", "B*.sql", len(jobs["bronze"]), "bronze 表"),
        ("02-bronze-jobs", "*.py", len(jobs["bronze"]), "bronze 作业"),
        ("04-silver-jobs", "*.sql", None, "silver SQL 作业"),
        ("04-silver-jobs", "*.py", None, "silver PyODPS 待转换"),
        ("06-gold-jobs", "*.sql", len(jobs["gold"]), "gold 作业"),
        ("05-gold-ddl", "*.sql", want["gold"], "gold 表"),
        ("07-export-ddl", "*.sql", want["export"], "出湖表"),
        ("08-export-jobs", "*.py", len(jobs["export"]), "出湖作业"),
    ]

    problems = []
    sil_sql = len([f for f in (proj / "04-silver-jobs").glob("*.sql")])
    sil_py = len([f for f in (proj / "04-silver-jobs").glob("*.py") if not f.name.endswith(".source.py")])
    sil_ddl = len(list((proj / "03-silver-ddl").glob("*.sql")))

    for d, pat, exp, label in LAYOUT:
        files = [f for f in (proj / d).rglob(pat) if not re.match(r"^\d\d-", f.name)]
        got = len(files)
        if exp is None:
            print(f"  ..  {d:18s} {pat:6s} {got:3d}  {label}")
            continue
        ok = "OK " if got == exp else "!! "
        if got != exp:
            problems.append(f"{label}: {d}/{pat} 期望 {exp} 实际 {got}")
        print(f"  {ok}{d:18s} {pat:6s} {got:3d} / {exp}  {label}")

    # silver: sql + pyodps == jobs, ddl == jobs - pyodps - probe
    if sil_sql + sil_py != len(jobs["silver"]):
        problems.append(f"silver 作业 {sil_sql}+{sil_py} != {len(jobs['silver'])}")
    print(f"  {'OK ' if sil_sql + sil_py == len(jobs['silver']) else '!! '}"
          f"04-silver-jobs     合计 {sil_sql}+{sil_py} / {len(jobs['silver'])}  (SQL + PyODPS)")
    print(f"  ..  03-silver-ddl      *.sql  {sil_ddl:3d}  (silver 作业 - PyODPS - 无目标探针)")

    pl = list((proj / "09-orchestration" / "pipelines").glob("*.json"))
    print(f"  {'OK ' if pl else '!! '}09-orchestration  pipelines {len(pl)}")

    nb = list(proj.rglob("*.ipynb"))
    total_jobs = sum(len(v) for v in jobs.values())
    print(f"  {'OK ' if len(nb) >= total_jobs else '!! '}notebooks        {len(nb)} (>= {total_jobs})")
    if len(nb) < total_jobs:
        problems.append(f"notebook {len(nb)} < {total_jobs}")

    # JSON validity
    bad = 0
    for p in proj.rglob("*.json"):
        try:
            json.loads(p.read_text(encoding="utf-8"))
        except Exception:                                     # noqa: BLE001
            bad += 1
            problems.append(f"JSON 非法: {p.relative_to(proj)}")
    print(f"  {'OK ' if not bad else '!! '}json valid       {len(list(proj.rglob('*.json')))} files, {bad} bad")

    # *_mf always
    exp_rows = [r for r in mp if r["layer"] == "export"]
    no_mf = [r["job"] for r in exp_rows if not r["target_mysql_table"].endswith("_mf")]
    print(f"  {'OK ' if not no_mf else '!! '}export _mf       {len(exp_rows)} rows, {len(no_mf)} without _mf")
    if no_mf:
        problems.append(f"出湖表缺 _mf: {no_mf}")

    print()
    if problems:
        print("problems:")
        for p in problems:
            print("  -", p)
        return 1
    print("all layers complete")
    return 0


if __name__ == "__main__":
    sys.exit(main())