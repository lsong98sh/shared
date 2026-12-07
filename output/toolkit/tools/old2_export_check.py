"""old2 出湖层前提核对：连接种子、出湖映射、参考表、_mf DDL。"""
from __future__ import annotations

import json
import re
from pathlib import Path

PROJ = Path(__file__).resolve().parents[2] / "old2"


def main() -> None:
    print("=== 连接种子 ===")
    p = PROJ / "01-framework-ddl/01-seed-connection.sql"
    if p.exists():
        rows = re.findall(r"VALUES\s*\(\s*'sit'\s*,\s*'(\w+)'\s*,\s*'([^']+)'\s*,\s*'([^']+)'",
                          p.read_text(encoding="utf-8"))
        for lg, db, host in rows:
            print(f"  {lg:12s} {db:32s} {host}")
        print(f"  共 {len(rows)} 行")
    else:
        print("  缺 01-seed-connection.sql")

    print("\n=== 出湖映射种子 ===")
    q = PROJ / "07-export-ddl/00-seed-export-mapping.sql"
    if q.exists():
        t = q.read_text(encoding="utf-8")
        n = len(re.findall(r"^INSERT INTO framework\.t_export_mapping", t, re.M))
        print(f"  {n} 行 INSERT")
        m = re.search(r"VALUES\s*\('sit',\s*'(\w+)',\s*'(\w+)',\s*'(\w+)',\s*'([^']+)',\s*'([^']+)'", t)
        if m:
            print(f"  样例: {m.group(1)} {m.group(2)}.{m.group(3)} -> {m.group(4)}.{m.group(5)}")
    else:
        print("  缺 00-seed-export-mapping.sql")

    print("\n=== 参考表 seed ===")
    r = PROJ / "03-silver-ddl/00-seed-reference.sql"
    print(f"  存在: {r.exists()}")

    print("\n=== _mf DDL ===")
    d = PROJ / "07-export-ddl/00-CREATE-ALL-MF.sql"
    if d.exists():
        t = d.read_text(encoding="utf-8")
        print(f"  CREATE 语句 {len(re.findall(r'CREATE TABLE IF NOT EXISTS', t))} 条，"
              f"库 {set(re.findall(r'`(bmereport)`', t))}")
    else:
        print("  缺 00-CREATE-ALL-MF.sql")

    print("\n=== 出湖作业是否引用未定义的 framework 表 ===")
    need = set()
    for f in (PROJ / "08-export-jobs").glob("*.py"):
        t = f.read_text(encoding="utf-8")
        for m in re.finditer(r"framework\.(\w+)", t):
            need.add(m.group(1))
    print(f"  引用: {sorted(need)}")

    print("\n=== 更正作业用的 bronze 表列数 vs 更正表 DDL 列数 ===")
    import subprocess
    for key, ddl in (("S031", "silver_job_sit_correct_trans_order"),
                     ("S032", "silver_job_sit_correct_agent_buyer_created_tax_invoice"),
                     ("S033", "silver_job_sit_correct_paymt_payment_mpgs_trans_record")):
        p2 = PROJ / "03-silver-ddl" / f"{ddl}.sql"
        n = len(re.findall(r"^\s*`", p2.read_text(encoding="utf-8"), re.M)) if p2.exists() else -1
        print(f"  {key}  {ddl:58s} {n} 列")


if __name__ == "__main__":
    main()