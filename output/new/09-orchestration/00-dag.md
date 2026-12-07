# 09-orchestration · legacy DAG

节点 102，层级 11（L00–L10），边 92。

依赖来源：DataWorks `prerequisites`（权威）+ 表血缘（仅在不成环时补充）。

| 层 | 作业数 | 构成 |
|---:|---:|---|
| L00 | 49 | bronze 48、silver 1 |
| L01 | 5 | bronze 2、silver 3 |
| L02 | 4 | silver 4 |
| L03 | 1 | silver 1 |
| L04 | 1 | silver 1 |
| L05 | 2 | silver 2 |
| L06 | 11 | gold 8、silver 3 |
| L07 | 14 | export 5、gold 6、silver 3 |
| L08 | 10 | export 9、silver 1 |
| L09 | 3 | gold 2、silver 1 |
| L10 | 2 | export 2 |

## 跨轮依赖（4 条，血缘上成环、DataWorks 未声明）

这些边读的是**上一轮**的表快照，不能再加同轮依赖，否则成环：

- `report_buyer_created_tax_invoice_support <- pams_reports_balance_report_3.3.2 (via dws_buyer_created_tax_invoice_listing_report)`
- `report_ta_ewallet_account_balance_detail_support <- pams_reports_balance_report_3.3.1 (via dws_ta_account_balance_detail_report_for_ewallet)`
- `report_ta_ewallet_account_balance_detail_support <- pams_reports_balance_report_3.3.2 (via dws_ta_account_balance_detail_report_for_ewallet)`
- `report_tax_invoice_support <- pams_reports_balance_report_3.3.2 (via dws_tax_invoice_listing_report)`

> 处理：这些表在 Spark 里读的是上一轮结果，与 MaxCompute 的 `ds` 单分区语义一致。
> 若需要同轮一致，应改成把该表拆成两份（本轮/上轮）或在作业内显式取上一轮快照。
