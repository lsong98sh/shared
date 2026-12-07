"""Check the specific defects the second review pass reported."""
from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PROJ = ROOT / "old"


def scan(label: str, pattern: str, dirs=("04-silver-jobs", "06-gold-jobs", "08-export-jobs")) -> None:
    rx = re.compile(pattern, re.I)
    hits = []
    for d in dirs:
        for f in (PROJ / d).rglob("*.sql"):
            n = len(rx.findall(f.read_text(encoding="utf-8")))
            if n:
                hits.append((f.stem.split("__")[0], n))
        for f in (PROJ / d).rglob("*.py"):
            if f.name.endswith(".source.py"):
                continue
            n = len(rx.findall(f.read_text(encoding="utf-8")))
            if n:
                hits.append((f.stem.split("__")[0], n))
    total = sum(n for _, n in hits)
    flag = "OK " if total == 0 else "BAD"
    print(f"  [{flag}] {label:34s} {total:4d} 处  {sorted(set(k for k, _ in hits))[:6]}")


print("== 第二轮复核点名的缺陷 ==")
scan("出湖 {{c}} 占位", r"\{\{c\}\}")
scan("ON AND 悬挂", r"\bON\s+AND\b")
scan("单参 nvl/coalesce 丢第二参", r"\bcoalesce\s*\(\s*[^,()]+\)\s*(?:<>|!=|IS)")
scan("单参 regexp_replace", r"regexp_replace\s*\(\s*[^,()]+\s*\)")
scan("wm_concat 双参残留", r"collect_list\s*\(\s*'")
scan("未替换生成器占位符", r"@@\w+@@")
scan("限定名残留", r"rws_pams_report_prd\.|rws_ods_prd\.|rws_ads_prd\.")

print()
print("== IN 列表是否被截断（抽查多值列表数量） ==")
for key in ("S016", "S017", "S018", "S014"):
    for f in (PROJ / "04-silver-jobs").glob(f"{key}__*.sql"):
        t = f.read_text(encoding="utf-8")
        multi = len(re.findall(r"(?i)\bin\s*\([^)]*,[^)]*\)", t))
        single = len(re.findall(r"(?i)\bin\s*\(\s*'[^']*'\s*\)", t))
        print(f"  {key}: 多值 IN {multi} 个, 单值 IN {single} 个")

print()
print("== S009 LIMIT 1 全表覆盖 ==")
for f in (PROJ / "04-silver-jobs").glob("S009__*.sql"):
    t = f.read_text(encoding="utf-8")
    print(f"  LIMIT 1 出现 {t.upper().count('LIMIT 1')} 次；自读自写: {'CREATE OR REPLACE TABLE bme.bronze_raw_transaction_trans_sub_order_product_spec' in t}")