"""Probe the DW table DDL parser."""
import pathlib
import dwtables

ROOT = pathlib.Path(__file__).resolve().parents[3]      # workspace root
d = dwtables.load(ROOT / "dataworks-new/src/tables")
print("解析到表:", len(d))

for name in ("dws_attractions_sales_report_ta_tmp2",
             "dws_ta_account_balance_detail_report_for_ewallet",
             "temp_pams_order_json_decode"):
    cols = d.get(name)
    print(f"  {name}: {len(cols) if cols else '—'} 列", (cols or [])[:5])
