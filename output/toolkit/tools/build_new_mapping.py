"""Build mapping.csv for the new (SAP) project, mirroring the legacy conventions.

  bronze  : bronze_raw_<logical_db>_<mysql_table>       (schema by physical db)
  silver  : silver_job_<DataWorks node name>            (parms)
  gold    : gold_report_<target_db>_<target_table>      (parms)
  export  : <target_db>.<target_table>_mf
"""
from __future__ import annotations

import csv
import json
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
NEW = ROOT / "new"
PARSE = NEW / "_parse"
CON = NEW / "contracts"
MSF = ROOT / "toolkit"

DS = {
    "PAMS_AGENT": ("agent", "rwsdb_uat_agent", "parms"),
    "PAMS_USER": ("user", "rwsdb_uat_user", "parms"),
    "PAMS_PAYMENT": ("payment", "paymentdb", "bme"),
    "PAMS_PRODUCT": ("product", "productdb_new", "bme"),
    "PAMS_TRANSACTION": ("transaction", "transactiondb_new", "bme"),
    "PAMS_REPORT": ("report", "bmereportuat", "bme"),
}

FIELDS = ["key", "variant", "layer", "job", "logical_db", "mysql_db", "mysql_table",
          "lakehouse_schema", "lakehouse_table", "primary_keys", "watermark_column",
          "incremental_strategy", "target_mysql_db", "target_mysql_table",
          "source_baseline", "source_modified", "is_enabled"]


def load_source_inventory() -> dict[tuple[str, str], dict]:
    """(mysql_db, mysql_table) -> row from the legacy source inventory."""
    p = MSF / "contracts/source-tables.csv"
    inv = {}
    for r in csv.DictReader(p.open(encoding="utf-8-sig")):
        inv[(r["mysql_db"].lower(), r["mysql_table"].lower())] = r
    return inv


def main() -> None:
    jobs = json.loads((PARSE / "jobs.json").read_text(encoding="utf-8"))
    closure = json.loads((CON / "closure.json").read_text(encoding="utf-8"))
    in_closure = {j["name"] for j in closure["jobs"]}
    inv = load_source_inventory()

    rows: list[dict] = []
    b = s = g = 0

    # ---------- bronze：入湖作业 ----------
    ing = sorted([j for j in jobs if j.get("kind") == "ingest" and j["name"] in in_closure],
                 key=lambda x: x["name"])
    missing_inv = []
    for j in ing:
        b += 1
        logical, mysql_db, schema = DS.get(j.get("src_ds"), ("unknown", "unknown", "bme"))
        mt = (j.get("src_table") or "").lower()
        key = (mysql_db, mt)
        src = inv.get(key)
        if not src:
            missing_inv.append(key)
        rows.append({
            "key": f"B{b:03d}",
            "variant": "new",
            "layer": "bronze",
            "job": j["name"],
            "logical_db": logical,
            "mysql_db": mysql_db,
            "mysql_table": j.get("src_table"),
            "lakehouse_schema": schema,
            "lakehouse_table": f"bronze_raw_{logical}_{mt}",
            "primary_keys": (src or {}).get("pk_columns", ""),
            "watermark_column": (src or {}).get("watermark_column", ""),
            "incremental_strategy": (src or {}).get("incremental_strategy", "FULL_ONLY_NO_TS"),
            "target_mysql_db": "", "target_mysql_table": "",
            "source_baseline": f"dataworks-new/src/workflows/BUSINESS_PAMS/workflow.xml#{j['name']}",
            "source_modified": "", "is_enabled": "true",
        })

    # ---------- silver：SQL 节点 ----------
    sql = sorted([j for j in jobs if j["type"] == "ODPS_SQL" and j["name"] in in_closure],
                 key=lambda x: x["name"])
    for j in sql:
        s += 1
        name = j["name"].lower()
        rows.append({
            "key": f"S{s:03d}",
            "variant": "new",
            "layer": "silver",
            "job": j["name"],
            "logical_db": "", "mysql_db": "", "mysql_table": "",
            "lakehouse_schema": "parms",
            "lakehouse_table": f"silver_job_sit_{name}",
            "primary_keys": "", "watermark_column": "", "incremental_strategy": "",
            "target_mysql_db": "", "target_mysql_table": "",
            "source_baseline": f"dataworks-new/src/workflows/BUSINESS_PAMS/workflow.xml#{j['name']}",
            "source_modified": "", "is_enabled": "true",
        })

    # ---------- PyODPS ----------
    py = sorted([j for j in jobs if j["type"] == "PYODPS3" and j["name"] in in_closure],
                key=lambda x: x["name"])
    for j in py:
        s += 1
        rows.append({
            "key": f"S{s:03d}", "variant": "new", "layer": "silver", "job": j["name"],
            "logical_db": "", "mysql_db": "", "mysql_table": "",
            "lakehouse_schema": "parms", "lakehouse_table": f"silver_job_sit_{j['name'].lower()}",
            "primary_keys": "", "watermark_column": "", "incremental_strategy": "",
            "target_mysql_db": "", "target_mysql_table": "",
            "source_baseline": f"dataworks-new/src/workflows/BUSINESS_PAMS/workflow.xml#{j['name']}",
            "source_modified": "", "is_enabled": "true",
        })

    # ---------- gold + export ----------
    # gold 行挂在「产出该报表的 SQL 节点」上（和旧工程一致），不是出湖作业
    # 表 -> 产出节点：Outputs 只发布节点名，真正的表在 SQL 文本里
    import re as _re
    _CODE = NEW / "_parse/code"
    _WRITE = _re.compile(r"(?is)\b(?:insert\s+overwrite\s+table|create\s+table(?:\s+if\s+not\s+exists)?)\s+"
                         r"(?:`?[\w]+`?\s*\.\s*)?`?([\w.]+)`?")
    by_out: dict[str, list[dict]] = {}
    for j in jobs:
        names = set()
        for o in j.get("outputs", []):
            names.add((o.split(".", 1)[1] if "." in o else o).lower())
        safe = _re.sub(r"[^\w.-]", "_", j["name"])
        f = _CODE / f"{safe}.txt"
        if f.exists():
            for m in _WRITE.finditer(f.read_text(encoding="utf-8", errors="ignore")):
                names.add(m.group(1).strip("`").lower())
        for n in names:
            by_out.setdefault(n, []).append(j)

    exports = list(csv.DictReader((CON / "exports.csv").open(encoding="utf-8-sig")))
    unresolved = []
    for e in sorted(exports, key=lambda x: x["job"]):
        g += 1
        tgt = e["target_table"].lower()
        src_tbl = (e["source_table"] or "").lower()
        prod = by_out.get(src_tbl, [])
        gold_job = prod[0]["name"] if prod else None
        if not gold_job:
            unresolved.append((e["job"], src_tbl))
        gold_tbl = f"gold_report_bmereport_{tgt}"
        rows.append({
            "key": f"S{800 + g:03d}", "variant": "new", "layer": "gold",
            "job": gold_job or e["job"],
            "logical_db": "", "mysql_db": "", "mysql_table": "",
            "lakehouse_schema": "parms", "lakehouse_table": gold_tbl,
            "primary_keys": "", "watermark_column": "", "incremental_strategy": "",
            "target_mysql_db": "bmereport", "target_mysql_table": tgt,
            "source_baseline": e["source_table"], "source_modified": "", "is_enabled": "true",
        })
        rows.append({
            "key": f"G{g:03d}", "variant": "new", "layer": "export", "job": e["job"],
            "logical_db": "", "mysql_db": "", "mysql_table": "",
            "lakehouse_schema": "parms", "lakehouse_table": gold_tbl,
            "primary_keys": "", "watermark_column": "", "incremental_strategy": "",
            "target_mysql_db": "bmereport", "target_mysql_table": f"{tgt}_mf",
            "source_baseline": e["source_table"], "source_modified": "", "is_enabled": "true",
        })

    CON.mkdir(parents=True, exist_ok=True)
    out = NEW / "10-mapping/mapping.csv"
    out.parent.mkdir(parents=True, exist_ok=True)
    with out.open("w", encoding="utf-8-sig", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=FIELDS)
        w.writeheader()
        w.writerows(rows)

    print(f"mapping -> {out.relative_to(ROOT)}  共 {len(rows)} 行")
    print("  by layer:", dict(Counter(r["layer"] for r in rows)))
    if unresolved:
        print(f"\n  !! 找不到产出节点的报表 {len(unresolved)} 张:")
        for j, t_ in unresolved:
            print("     ", j, "<-", t_)
    print("  bronze by schema:", dict(Counter(r["lakehouse_schema"] for r in rows if r["layer"] == "bronze")))
    if missing_inv:
        print(f"\n  !! 源表清单里找不到的 {len(missing_inv)} 张（策略需人工定）:")
        for k in missing_inv:
            print("     ", k)


if __name__ == "__main__":
    main()