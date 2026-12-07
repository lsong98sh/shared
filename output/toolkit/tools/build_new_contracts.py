"""Build contracts for the new (SAP) DataWorks project from the parsed .dwma graph.

Output: new/contracts/*.csv|json
  exports.csv      22 DI export jobs (16 keep after excluding the 4 deprecated reports)
  closure.json     needed SQL nodes + ingest jobs
  ingest.csv       ingest jobs with reader/writer column lists
"""
from __future__ import annotations

import csv
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PARSE = ROOT / "new/_parse"
OUT = ROOT / "new/contracts"

DEPRECATED = ("report_sales_incentive", "report_attendance_incentive",
              "report_attraction_transaction", "report_attraction_expired")


def tbl(x: str) -> str:
    """去掉项目前缀，保留表名里的点（节点名常带 3.7 / 1.1.1 这类版本号）。"""
    s = x.strip()
    return (s.split(".", 1)[1] if "." in s else s).lower()


def main() -> None:
    jobs = json.loads((PARSE / "jobs.json").read_text(encoding="utf-8"))
    for j in jobs:
        j["inputs"] = [tbl(i) for i in j.get("inputs", [])]
        j["outputs"] = [tbl(o) for o in j.get("outputs", []) if not re.search(r"\.\d+_out$", o)]

    by_out = defaultdict(list)
    for j in jobs:
        for o in j["outputs"]:
            by_out[o].append(j)

    exports = [j for j in jobs if j.get("kind") == "export"]
    ingests = [j for j in jobs if j.get("kind") == "ingest"]
    sqls = [j for j in jobs if j["type"] == "ODPS_SQL"]

    print(f"export {len(exports)}  ingest {len(ingests)}  sql {len(sqls)}")

    keep = [e for e in exports if not str(e.get("dst_table", "")).startswith(DEPRECATED)]
    drop = [e for e in exports if str(e.get("dst_table", "")).startswith(DEPRECATED)]
    print(f"出湖保留 {len(keep)}，剔除弃用 {len(drop)}")
    for e in drop:
        print(f"  [DROP] {e['name']:44s} -> {e['dst_table']}")

    # ---- 反向闭包：从出湖源表回溯到入库作业 ----
    need_jobs: set[str] = set()
    stack = [j["name"] for j in keep]
    while stack:
        cur = stack.pop()
        if cur in need_jobs:
            continue
        need_jobs.add(cur)
        job = next((j for j in jobs if j["name"] == cur), None)
        if not job:
            continue
        # 出湖作业的源表；SQL 节点的输入表
        deps = []
        if job.get("kind") == "export" and job.get("src_table"):
            deps.append(job["src_table"])
        deps += job["inputs"]
        for t in deps:
            for prod in by_out.get(t, []):
                if prod["name"] not in need_jobs:
                    stack.append(prod["name"])

    closure = [j for j in jobs if j["name"] in need_jobs]
    print(f"\n闭包内作业 {len(closure)}: " + str(dict(Counter(j['type'] for j in closure))))
    ing_need = [j for j in closure if j.get("kind") == "ingest"]
    sql_need = [j for j in closure if j["type"] == "ODPS_SQL"]
    py_need = [j for j in closure if j["type"] == "PYODPS3"]
    print(f"  入库 {len(ing_need)}  SQL {len(sql_need)}  PyODPS {len(py_need)}")

    OUT.mkdir(parents=True, exist_ok=True)

    # ---- 出湖清单 ----
    with (OUT / "exports.csv").open("w", encoding="utf-8-sig", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["job", "source_table", "target_table", "column_count", "columns"])
        for e in keep:
            w.writerow([e["name"], e.get("src_table"), e.get("dst_table"),
                        len(e.get("columns") or []), "|".join(e.get("columns") or [])])

    # ---- 入库清单 ----
    with (OUT / "ingest.csv").open("w", encoding="utf-8-sig", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["job", "mysql_table", "lake_table", "column_count", "columns"])
        for e in sorted(ing_need, key=lambda x: x["name"]):
            w.writerow([e["name"], e.get("src_table"), e.get("dst_table"),
                        len(e.get("columns") or []), "|".join(e.get("columns") or [])])

    # ---- 闭包明细 ----
    (OUT / "closure.json").write_text(json.dumps({
        "jobs": [{"name": j["name"], "type": j["type"], "kind": j.get("kind"),
                  "folder": j["folder"], "inputs": j["inputs"], "outputs": j["outputs"]}
                 for j in closure],
        "excluded_exports": [{"job": e["name"], "target": e.get("dst_table")} for e in drop],
        "not_in_closure": [{"name": j["name"], "type": j["type"], "kind": j.get("kind")}
                           for j in jobs if j["name"] not in need_jobs],
    }, ensure_ascii=False, indent=1), encoding="utf-8")

    print(f"\n-> {OUT.relative_to(ROOT)}/exports.csv, ingest.csv, closure.json")
    print("\n闭包外的作业（不迁）:")
    for j in jobs:
        if j["name"] not in need_jobs:
            print(f"  {j['name'][:52]:52s} {j['type']:10s} {j.get('kind','')}")


if __name__ == "__main__":
    main()