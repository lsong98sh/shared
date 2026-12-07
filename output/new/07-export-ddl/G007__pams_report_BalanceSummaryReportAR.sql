-- ---------------------------------------------------------------------------
-- key      : G007
-- job      : pams_report_BalanceSummaryReportAR
-- layer    : export
-- target   : bmereport.report_ta_ar_account_balance_summary_mf
-- source   : 湖内 parms.gold_report_bmereport_report_ta_ar_account_balance_summary
-- columns  : 20  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_ta_ar_account_balance_summary_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.transaction_month',
  `category_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.category_type',
  `category_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.category_name',
  `customer_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.customer_group',
  `customer_group_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.customer_group_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.customer_name',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.people_soft_customer_id',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.pams_customer_id',
  `opening_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.opening_balance',
  `payment` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.payment',
  `utilized_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.utilized_amount',
  `closing_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.closing_balance',
  `threshold` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.threshold',
  `credit_limit` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.credit_limit',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.update_time',
  `sales_update` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.sales_update',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BalanceSummaryReportAR 出湖表（_mf）';
