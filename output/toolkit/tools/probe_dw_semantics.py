"""Confirm two audit questions against the DataWorks sources.

Q3a: does dws_attractions_sales_report_ta_tmp2 declare order_date_special_define /
     created_by / offer_commission_gst_amount?  (i.e. CTAS needs aliases or not)
Q3b: does dtp_pams_prod_ticket_product_detail have a producer node in DataWorks?
"""
from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]      # workspace root
DW = ROOT / "dataworks-new"

# ---- Q3a
p = DW / "src/tables/dws_attractions_sales_report_ta_tmp2.xml"
t = p.read_text(encoding="utf-8", errors="replace")
m = re.search(r"CREATE TABLE.*?\((.*?)\)\s*STORED", t, re.S)
body = m.group(1) if m else ""
cols = re.findall(r"\b(\w+)\s+(?:STRING|BIGINT|INT|DECIMAL|DATETIME|TIMESTAMP|DOUBLE)", body.replace("\\n", "\n").replace("\\t", " "))
print(f"Q3a tmp2 DDL 解析到 {len(cols)} 列")
for want in ("order_date_special_define", "created_by", "offer_commission_gst_amount"):
    print(f"   {want}: {'有' if want in cols else '无'}")

# ---- Q3b
wf = DW / "src/workflows/BUSINESS_PAMS/workflow.xml"
x = wf.read_text(encoding="utf-8", errors="replace")
name = "dtp_pams_prod_ticket_product_detail"
print(f"\nQ3b {name} 在 workflow 中出现 {x.count(name)} 次")

# 找 Outputs 里声明该表的节点
producers = []
for nm in re.finditer(r"<Node\b[^>]*\bname=\"([^\"]+)\"", x):
    start = nm.start()
    nxt = x.find("<Node ", start + 10)
    seg = x[start: nxt if nxt > 0 else len(x)]
    out = re.search(r"<Outputs>(.*?)</Outputs>", seg, re.S)
    if out and f"{name}_f" in out.group(1):
        producers.append(nm.group(1))
print("   声明产出该表的节点:", producers or "（无）")
