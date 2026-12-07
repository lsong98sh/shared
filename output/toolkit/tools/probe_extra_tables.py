"""new 的 12 张新增入湖表：在闭包里的节点与下游。"""
from __future__ import annotations

import csv
import json
from pathlib import Path

OUT = Path(__file__).resolve().parents[2]
n = {r["job"]: r for r in csv.DictReader((OUT / "new/10-mapping/mapping.csv").open(encoding="utf-8-sig"))
     if r["layer"] == "bronze"}
extra = ["account_book", "agent_commission_calculate_attribute", "agent_order_invoice_mapping",
         "agent_reconcile", "agent_sub_ta_profile", "agent_sub_ta_relation",
         "pay_trans_order_detail", "prod_galaxy_sub_item_plu", "prod_offer_attribute",
         "prod_offer_detail", "prod_offer_detail_group", "trans_template_instance"]

d = json.loads((OUT / "new/contracts/closure.json").read_text(encoding="utf-8"))
jd = {j["name"]: j for j in d.get("jobs", [])}

for t in extra:
    hit = None
    for name, j in jd.items():
        outs = j.get("outputs") or []
        if outs and t in outs[0]:
            hit = name
            break
    print(f"  {t:38s} 节点: {hit or '-'}")

print()
print("=== 消费方（silver 里读这些 bronze 表的作业）===")
import re
for t in extra:
    readby = set()
    for f in (OUT / "new/04-silver-jobs").glob("*.sql"):
        tt = f.read_text(encoding="utf-8")
        for m in re.finditer(r"(?i)\bbronze_raw_\w*", tt):
            if t in m.group(0).lower():
                readby.add(f.stem.split("__")[0])
    print(f"  {t:38s} 被读于: {sorted(readby) or '-'}")