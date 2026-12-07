"""Build export contracts for the new project from the parsed DataX export jobs.

Outputs (legacy-compatible):
  contracts/export-tables.csv   job,variant,source_table,target_datasource,target_db,target_table,target_table_mf,column_count,pre_sql,post_sql
  contracts/report-contract.json  {"mapping": {table: [[name, ordinal, type, nullable, default, key, extra], ...]}}
"""
from __future__ import annotations

import csv
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
NEW = ROOT / "new"
PARSE = NEW / "_parse"
CON = NEW / "contracts"
OLD_CON = ROOT / "toolkit/contracts"

# MaxCompute 类型 -> 报表侧类型（保守推断，和旧契约保持同类）
TYPE_MAP = {"STRING": "varchar(255)", "BIGINT": "bigint", "INT": "int", "INTEGER": "int",
            "DOUBLE": "double", "DECIMAL": "decimal(20,2)", "BOOLEAN": "tinyint(1)",
            "TIMESTAMP": "datetime", "DATETIME": "datetime", "DATE": "date"}


def decode_code(raw: str) -> str:
    import html
    s = html.unescape(raw)
    s2 = s.replace("\r\n", "\n").replace("\n", "\\n").replace("\t", "\\t")
    try:
        return json.loads('"' + s2 + '"')
    except Exception:
        out = s.replace("\\n", "\n").replace("\\t", "\t").replace('\\"', '"').replace("\\'", "'")
        return re.sub(r"\\u([0-9a-fA-F]{4})", lambda m: chr(int(m.group(1), 16)), out)


def mc_types() -> dict[str, dict[str, str]]:
    """table -> {column: type} from src/tables/*.xml"""
    out: dict[str, dict[str, str]] = {}
    tdir = ROOT / "dataworks-new/src/tables"
    for f in tdir.glob("*.xml"):
        txt = decode_code(f.read_text(encoding="utf-8", errors="ignore"))
        m = re.search(r"(?is)CREATE\s+TABLE[^(]*\((.*?)\)\s*(?:PARTITIONED|STORED|$)", txt)
        if not m:
            continue
        name = f.stem.lower()
        cols = {}
        for line in m.group(1).split(","):
            parts = line.strip().split()
            if len(parts) >= 2:
                cn = parts[0].strip("`").lower()
                ct = parts[1].upper().split("(")[0]
                cols[cn] = TYPE_MAP.get(ct, "varchar(255)")
        out[name] = cols
    return out


def main() -> None:
    jobs = json.loads((PARSE / "jobs.json").read_text(encoding="utf-8"))
    keep = {j["name"] for j in
            json.loads((CON / "closure.json").read_text(encoding="utf-8"))["jobs"]}
    old_map = {}   # 旧契约的 mapping 只有「标题/表名/湖内表」，列类型改走 MaxCompute DDL
    mc = mc_types()

    # 逐作业重新解一遍 DataX 取 columns / preSql / postSql
    rows = []
    contract = {}
    for j in sorted([x for x in jobs if x.get("kind") == "export"], key=lambda x: x["name"]):
        # 直接用 parse_dwma 已经解出来的字段，避免二次解析被反转义破坏的 JSON
        tgt = j.get("dst_table")
        src = j.get("src_table")
        cols = j.get("columns") or []
        pre = j.get("pre_sql") or ""
        post = j.get("post_sql") or ""
        if isinstance(pre, list):
            pre = pre[0] if pre else ""
        if isinstance(post, list):
            post = post[0] if post else ""
        if not tgt or not cols:
            print(f"  ! {j['name']}: 缺目标表或列清单，跳过")
            continue
        rows.append([j["name"], "改动后", src, "PAMS_REPORT", "bmereport", tgt,
                     f"{tgt}_mf", len(cols), pre, post])

        # 列类型：旧契约优先，其次 MaxCompute DDL，最后 varchar
        old = {}
        mc_cols = mc.get((src or "").lower(), {})
        entries = []
        for i, c in enumerate(cols):
            lc = c.lower()
            if lc in old:
                e = list(old[lc])
                e[1] = i
            else:
                e = [lc, i, mc_cols.get(lc, "varchar(255)"), "YES", None, "", ""]
            entries.append(e)
        contract[tgt] = entries

    with (CON / "export-tables.csv").open("w", encoding="utf-8-sig", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["job", "variant", "source_table", "target_datasource", "target_db",
                    "target_table", "target_table_mf", "column_count", "pre_sql", "post_sql"])
        w.writerows(rows)

    (CON / "report-contract.json").write_text(json.dumps({
        "source": "dataworks-new .dwma DataX writer column lists",
        "mapping": contract,
    }, ensure_ascii=False, indent=1), encoding="utf-8")

    print(f"export-tables.csv: {len(rows)} 行")
    print(f"report-contract.json: {len(contract)} 张表")
    for t, e in list(contract.items())[:3]:
        print(f"  {t}: {len(e)} 列，前 3: {[x[0] for x in e[:3]]}")


if __name__ == "__main__":
    main()
