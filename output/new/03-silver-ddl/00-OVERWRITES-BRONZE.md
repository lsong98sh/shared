# silver 作业回写 bronze —— 必须决策的架构冲突

这些语句在原来 DataWorks 里是「入湖后原地加工」：DataX 同步 → merge 作业改写同一张表 → 下游读改好的表。
迁移到 Fabric 后它们会**覆盖 bronze**，破坏三件事：

1. bronze 不再是 MySQL 的纯镜像（规范 R-3.1）；
2. `CREATE OR REPLACE ... AS SELECT` 会丢掉 `_ingested_at` / `_batch_id`，
   下一轮增量 MERGE 的 `UPDATE SET *` 因列集不一致而失败（**第 1 天正常，第 2 天挂**）；
3. 行数漂移审计会把正常增量误报成删除。

## 受影响的语句

| key | 作业 | 被覆盖的 bronze 表 |
|---|---|---|
| S012 | `pams_reports_attractions_sales_3.2` | `parms.gold_report_bmereport_report_attractions_sales` |
| S012 | `pams_reports_attractions_sales_3.2` | `parms.gold_report_bmereport_report_attractions_sales_ta` |
| S013 | `pams_reports_balance_report_3.3.1` | `parms.gold_report_bmereport_report_ta_ar_account_balance_summary` |
| S013 | `pams_reports_balance_report_3.3.1` | `parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary` |
| S013 | `pams_reports_balance_report_3.3.1` | `parms.gold_report_bmereport_report_ta_ar_account_balance_detail` |
| S013 | `pams_reports_balance_report_3.3.1` | `parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail` |
| S014 | `pams_reports_balance_report_3.3.2` | `parms.gold_report_bmereport_report_tax_invoice` |
| S014 | `pams_reports_balance_report_3.3.2` | `parms.gold_report_bmereport_report_detail_transaction` |
| S014 | `pams_reports_balance_report_3.3.2` | `parms.gold_report_bmereport_report_buyer_created_tax_invoice` |
| S014 | `pams_reports_balance_report_3.3.2` | `parms.gold_report_bmereport_report_detail_transaction` |
| S014 | `pams_reports_balance_report_3.3.2` | `parms.gold_report_bmereport_report_detail_transaction` |
| S014 | `pams_reports_balance_report_3.3.2` | `parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail` |
| S014 | `pams_reports_balance_report_3.3.2` | `parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail` |
| S014 | `pams_reports_balance_report_3.3.2` | `parms.gold_report_bmereport_report_detail_transaction` |
| S014 | `pams_reports_balance_report_3.3.2` | `parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail` |
| S015 | `pams_reports_balance_ta_report_3.7` | `parms.gold_report_bmereport_report_ta_ar_account_balance_summary_ta` |
| S015 | `pams_reports_balance_ta_report_3.7` | `parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta` |
| S015 | `pams_reports_balance_ta_report_3.7` | `parms.gold_report_bmereport_report_ta_ar_account_balance_detail_ta` |
| S015 | `pams_reports_balance_ta_report_3.7` | `parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta` |
| S015 | `pams_reports_balance_ta_report_3.7` | `parms.gold_report_bmereport_report_tax_invoice_ta` |
| S015 | `pams_reports_balance_ta_report_3.7` | `parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta` |
| S015 | `pams_reports_balance_ta_report_3.7` | `parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta` |
| S015 | `pams_reports_balance_ta_report_3.7` | `parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta` |
| S016 | `pams_reports_fixed_commission_3.1` | `parms.gold_report_bmereport_report_fixed_commission` |
| S016 | `pams_reports_fixed_commission_3.1` | `parms.gold_report_bmereport_report_fixed_commission_ta` |

## 三个选项

| 方案 | 做法 | 代价 |
|---|---|---|
| A 保持现状 | 接受 bronze 可被加工，作业里补回 `_ingested_at`/`_batch_id` 透传 | 改 6 条语句；层纯度丢失 |
| B 拆到 silver | 这 6 张表产出 `silver_job_*_curated`，下游 163 处引用改名 | 改名机械但影响面大 |
| C 延迟到 silver 之后 | bronze 只进不出，加工逻辑并入下游 silver 作业 | 合并逻辑，工作量最大 |

**建议 B**：bronze 保持纯镜像，增量水位才站得住；163 处引用可由 mapping 统一改名，不需手改。
