"""Coverage: do the reference schema dumps contain every ingest source and export base table?"""
from __future__ import annotations

import csv
import re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]      # output/
REF = ROOT / "toolkit/refernces/业务库脚本"

CREATE = re.compile(r"CREATE\s+TABLE\s+`([^`]+)`\.`([^`]+)`", re.I)


def load_ref() -> tuple[dict[str, set[str]], list[Path]]:
    dbs: dict[str, set[str]] = defaultdict(set)
    files = list(REF.rglob("*.sql"))
    for f in files:
        t = f.read_text(encoding="utf-8", errors="replace")
        for m in CREATE.finditer(t):
            dbs[m.group(1)].add(m.group(2).lower())
        # 无库名前缀的单表文件（如 PAMS/agent_order_invoice_mapping.sql）
        for m in re.finditer(r"CREATE\s+TABLE\s+`([^`]+)`\s*\(", t, re.I):
            name = m.group(1)
            if "." not in name:
                dbs["<无库名>"].add(name.lower())
    return dbs, files


def main() -> None:
    dbs, files = load_ref()
    print("=== 参考包里的库 ===")
    for db, tabs in sorted(dbs.items(), key=lambda kv: -len(kv[1])):
        print(f"  {db:28s} {len(tabs):4d} 张表")
    print(f"  合计 {sum(len(v) for v in dbs.values())} 张，来自 {len(files)} 个文件\n")

    for proj in ("old", "new"):
        mp = list(csv.DictReader((ROOT / proj / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
        print(f"=== {proj} 入湖源表 ===")
        miss = []
        for r in mp:
            if r["layer"] != "bronze":
                continue
            db, tb = r["mysql_db"], r["mysql_table"].lower()
            if tb not in dbs.get(db, set()):
                miss.append((r["key"], db, tb))
        tot = sum(1 for r in mp if r["layer"] == "bronze")
        print(f"  源表 {tot} 张，参考包缺 {len(miss)} 张")
        for k, db, tb in miss:
            print(f"    缺 {k}  {db}.{tb}")

        print(f"=== {proj} 出湖目标 ===")
        exp = [r for r in mp if r["layer"] == "export"]
        base_miss = []
        for r in exp:
            tb = r["target_mysql_table"]
            base = tb[:-3] if tb.endswith("_mf") else tb
            if base.lower() not in dbs.get(r["target_mysql_db"], set()):
                base_miss.append((r["key"], r["target_mysql_db"], base))
        print(f"  出湖 {len(exp)} 张（_mf 是新表，本身不在参考包）")
        print(f"  其基表在参考包中缺失 {len(base_miss)} 张")
        for k, db, tb in base_miss:
            print(f"    缺 {k}  {db}.{tb}")
        print()


if __name__ == "__main__":
    main()