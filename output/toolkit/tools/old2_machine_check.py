"""old2 机械核对：bronze 引用是否都在 edh_raw 里、命名、编排、剪枝等价性。"""
from __future__ import annotations

import csv
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

OUT = Path(__file__).resolve().parents[2]
PROJ = OUT / "old2"
EDH = Path(r"E:\XJPprojects\shared\pre\edh_raw")

CREATE = re.compile(r"(?is)CREATE\s+TABLE\s+\[(\w+)\]\s*\.\s*\[([^\]]+)\]")


def edh_tables() -> dict[tuple[str, str], Path]:
    d = {}
    for f in EDH.rglob("*.sql"):
        t = f.read_text(encoding="utf-8", errors="replace")
        for m in CREATE.finditer(t):
            d[(m.group(1).lower(), m.group(2).lower())] = f
    return d


def main() -> None:
    edh = edh_tables()
    print(f"=== edh_raw 表 {len(edh)} 张 ===\n")

    # 1) 引用到的 bronze 是否都存在
    refs: set[tuple[str, str]] = set()
    for d in ("04-silver-jobs", "06-gold-jobs", "07-export-ddl"):
        for f in (PROJ / d).rglob("*.sql"):
            t = f.read_text(encoding="utf-8")
            for m in re.finditer(r"(?i)\b(pams|bme)\.(bronze_raw_\w+)", t):
                refs.add((m.group(1).lower(), m.group(2).lower()))
    missing = [r for r in refs if r not in edh]
    print(f"=== 1. bronze 引用 {len(refs)} 张 ===")
    print(f"  在 edh_raw 中缺失: {len(missing)}")
    for s, t in missing:
        print(f"    缺 {s}.{t}")

    # 2) 命名
    print("\n=== 2. 命名 ===")
    mp = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    bad = []
    for r in mp:
        t = r["lakehouse_table"]
        if r["layer"] == "silver" and not t.startswith("silver_job_sit_"):
            bad.append(("silver", r["key"], t))
        if r["layer"] == "gold" and not t.startswith("gold_report_bmereport_"):
            bad.append(("gold", r["key"], t))
        if r["layer"] == "export" and not r["target_mysql_table"].endswith("_mf"):
            bad.append(("export", r["key"], r["target_mysql_table"]))
    print(f"  违规 {len(bad)}: {bad[:5]}")
    print(f"  silver {sum(1 for r in mp if r['layer']=='silver')} / "
          f"gold {sum(1 for r in mp if r['layer']=='gold')} / "
          f"export {sum(1 for r in mp if r['layer']=='export')}")

    # 3) 编排
    print("\n=== 3. 编排 ===")
    PL = PROJ / "09-orchestration/pipelines"
    pls = {f.stem for f in PL.glob("*.json")}
    master = json.loads((PL / "pl_pams_daily_master.json").read_text(encoding="utf-8"))
    acts = [a["name"] for a in master["properties"]["activities"]]
    print(f"  pipelines {len(pls)}，master {len(acts)} 段")
    print(f"  入湖残留: {[p for p in pls if 'P1_ingest' in p]}")
    print(f"  首段: {acts[0]}  末段: {acts[-1]}")
    print(f"  引用不存在: {sorted(set(acts)-pls)}")
    print(f"  未被引用: {sorted(pls-set(acts)-{'pl_pams_daily_master'})}")

    # 4) 剪枝等价性：3 处更正的语义是否真的落到了更正表
    print("\n=== 4. 更正层等价性 ===")
    base = OUT / "toolkit/_baseline/prd_dataworks"
    s001 = (base / "PAMS_ACCOUNT_BOOK_FLOW_UPDATE.sql").read_text(encoding="utf-8")
    orders = re.findall(r"when order_no in \('([^']+)'\) then '([^']+)'", s001)
    s031 = next((PROJ / "04-silver-jobs").glob("S031__*.sql")).read_text(encoding="utf-8")
    got = re.findall(r"SET trans_time = '([^']+)'\s*\n\s*WHERE order_no = '([^']+)'", s031)
    got = [(o, t) for t, o in got]
    print(f"  基线订正 {len(orders)} 条，更正作业 {len(got)} 条")
    print(f"  一致: {sorted(orders) == sorted(got)}")
    for o, t in orders:
        if (o, t) not in got:
            print(f"    差 {o} -> {t}")

    s007 = (base / "dtp_pams_agent_agent_buyer_created_tax_invoice_merge.sql").read_text(encoding="utf-8")
    m = re.search(r"where\s+ds\s*=\s*100031\s*\n\s*and\s+(nvl\(status[^;]+);", s007, re.I)
    s032 = next((PROJ / "04-silver-jobs").glob("S032__*.sql")).read_text(encoding="utf-8")
    print(f"  基线过滤: {(m.group(1).strip() if m else '?')}")
    dm = re.search(r"DELETE FROM[\s\S]*?WHERE ([^;]+);", s032)
    print(f"  更正删除: {(dm.group(1).strip() if dm else '?')}")

    s008 = (base / "dtp_pams_paymt_payment_mpgs_trans_record_merge.sql").read_text(encoding="utf-8")
    m2 = re.search(r"and\s+(id\s*<>\s*\d+)", s008, re.I)
    s033 = next((PROJ / "04-silver-jobs").glob("S033__*.sql")).read_text(encoding="utf-8")
    dm2 = re.search(r"WHERE ([^;]+);", s033)
    print(f"  基线排除: {(m2.group(1) if m2 else '?')}")
    print(f"  更正删除: {(dm2.group(1).strip() if dm2 else '?')}")


if __name__ == "__main__":
    main()