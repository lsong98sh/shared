"""把 3 张更正表改回本工程命名：silver_corrected_* -> silver_job_sit_correct_*

silver/gold 层一律用本工程命名（silver_job_<env>_<节点名> / gold_report_<库>_<表>），
只有 bronze 引用 edh_raw 的表名。
"""
from __future__ import annotations

import csv
import json
import re
from pathlib import Path

PROJ = Path(__file__).resolve().parents[2] / "old2"

REN = {
    "silver_corrected_trans_order": "silver_job_sit_correct_trans_order",
    "silver_corrected_agent_buyer_created_tax_invoice":
        "silver_job_sit_correct_agent_buyer_created_tax_invoice",
    "silver_corrected_paymt_payment_mpgs_trans_record":
        "silver_job_sit_correct_paymt_payment_mpgs_trans_record",
}


def sub_text(t: str) -> tuple[str, int]:
    n = 0
    for old in sorted(REN, key=len, reverse=True):
        new = REN[old]
        pat = re.compile(rf"(?<![\w.]){re.escape(old)}(?![\w])", re.I)
        t, k = pat.subn(new, t)
        n += k
    return t, n


def main() -> None:
    total = 0
    files = []
    for d in ("03-silver-ddl", "04-silver-jobs", "06-gold-jobs", "09-orchestration", "10-mapping",
              "contracts", "workspace"):
        base = PROJ / d
        if not base.exists():
            continue
        for f in sorted(base.rglob("*")):
            if not f.is_file() or f.suffix not in (".sql", ".py", ".ipynb", ".json", ".csv", ".md"):
                continue
            t = f.read_text(encoding="utf-8", errors="replace")
            new, n = sub_text(t)
            if n:
                f.write_text(new, encoding="utf-8")
                total += n
                files.append((str(f.relative_to(PROJ)).replace("\\", "/"), n))
    print(f"文本替换 {total} 处，涉及 {len(files)} 个文件")
    for p, n in files[:16]:
        print(f"  {p[:62]:64s} {n}")

    # DDL 文件名
    print("\nDDL 文件改名:")
    for old, new in REN.items():
        src = PROJ / "03-silver-ddl" / f"{old}.sql"
        if src.exists():
            dst = PROJ / "03-silver-ddl" / f"{new}.sql"
            src.rename(dst)
            print(f"  {old}.sql -> {new}.sql")

    # mapping / item-map 的 lakehouse_table
    for rel, col in (("10-mapping/mapping.csv", "lakehouse_table"),
                     ("09-orchestration/manifests/item-map.csv", "source")):
        p = PROJ / rel
        if not p.exists():
            continue
        rows = list(csv.DictReader(p.open(encoding="utf-8-sig")))
        fields = list(rows[0].keys())
        for r in rows:
            for old, new in REN.items():
                if r.get(col, "").lower() == old:
                    r[col] = new
        with p.open("w", encoding="utf-8-sig", newline="") as fh:
            w = csv.DictWriter(fh, fieldnames=fields, extrasaction="ignore")
            w.writeheader()
            w.writerows(rows)
        print(f"  {rel}: {col} 已更新")

    # 残留检查
    left = 0
    for d in ("03-silver-ddl", "04-silver-jobs", "06-gold-jobs", "10-mapping"):
        for f in (PROJ / d).rglob("*"):
            if f.is_file() and f.suffix in (".sql", ".ipynb", ".csv"):
                t = f.read_text(encoding="utf-8", errors="replace")
                left += len(re.findall(r"silver_corrected_", t, re.I))
    print(f"\n残留 silver_corrected_: {left}")


if __name__ == "__main__":
    main()