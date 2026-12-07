-- ---------------------------------------------------------------------------
-- key      : G012
-- job      : pams_report_BalanceSummaryReportAR_TA
-- layer    : export
-- target   : bmereport.report_ta_ar_account_balance_summary_ta_mf
-- source   : 湖内 parms.gold_report_bmereport_report_ta_ar_account_balance_summary_ta
-- columns  : 14  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_ta_ar_account_balance_summary_ta_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.transaction_month',
  `opening_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.opening_balance',
  `payment` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.payment',
  `utilized_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.utilized_amount',
  `closing_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.closing_balance',
  `credit_limit` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.credit_limit',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.update_time',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.pams_customer_id',
  `sales_update` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.sales_update',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BalanceSummaryReportAR_TA 出湖表（_mf）';
