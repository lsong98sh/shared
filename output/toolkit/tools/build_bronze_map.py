"""建立 old2 的 bronze 替换映射：我们的逻辑名 -> edh_raw 里的真实表名。

edh_raw 命名：<schema>.bronze_raw_<物理库去连字符>__<mysql表>
"""
from __future__ import annotations

import csv
import json
import re
from collections import defaultdict
from pathlib import Path

EDH = Path(r"E:\XJPprojects\shared\pre\edh_raw")
OUT = Path(__file__).resolve().parents[2]          # shared/output
PROJ = OUT / "old2"

CREATE = re.compile(r"(?is)CREATE\s+TABLE\s+\[(\w+)\]\s*\.\s*\[([^\]]+)\]")


def load_edh() -> dict[str, tuple[str, str]]:
    """bronze 表名 -> (schema, table)"""
    out = {}
    for f in EDH.rglob("*.sql"):
        t = f.read_text(encoding="utf-8", errors="replace")
        for m in CREATE.finditer(t):
            sch, tbl = m.group(1), m.group(2)
            if tbl.lower().startswith("bronze_raw_"):
                out.setdefault(tbl.lower(), (sch, tbl))
    return out


def load_conn() -> dict[str, str]:
    p = PROJ / "01-bronze-ddl/01-seed-connection.sql"
    return {m.group(1): m.group(2) for m in
            re.finditer(r"VALUES\s*\(\s*'sit'\s*,\s*'(\w+)'\s*,\s*'([^']+)'",
                        p.read_text(encoding="utf-8"))}


def main() -> None:
    edh = load_edh()
    conn = load_conn()
    mp = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))

    mapping: dict[str, str] = {}
    missing = []
    for r in [x for x in mp if x["layer"] == "bronze"]:
        ours = r["lakehouse_table"].lower()
        phys = conn.get(r["logical_db"], "?").replace("-", "_").lower()
        want = f"bronze_raw_{phys}__{r['mysql_table'].lower()}"
        if want in edh:
            sch, tbl = edh[want]
            mapping[ours] = f"{sch}.{tbl}"
        else:
            missing.append((r["key"], ours, want))

    print(f"映射 {len(mapping)}/{len(mapping)+len(missing)}")
    for k, ours, want in missing:
        print(f"  缺 {k} {ours} -> {want}")

    # schema 分布
    cnt = defaultdict(int)
    for v in mapping.values():
        cnt[v.split(".")[0]] += 1
    print("  按 edh schema:", dict(cnt))

    dest = OUT / "old2/contracts/bronze-replace.json"
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(json.dumps(mapping, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"  写出 {dest}")

    for k in list(mapping)[:4]:
        print(f"    {k:52s} -> {mapping[k]}")


if __name__ == "__main__":
    main()