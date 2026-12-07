-- ---------------------------------------------------------------------------
-- key      : G010
-- job      : pams_report_BalanceDetailReportEW_TA
-- layer    : export
-- target   : bmereport.report_ta_ewallet_account_balance_detail_ta_mf
-- source   : 湖内 parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta
-- columns  : 31  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_ta_ewallet_account_balance_detail_ta_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.transaction_month',
  `transaction_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.transaction_type',
  `invoice_date` datetime COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.invoice_date',
  `invoice_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.invoice_number',
  `pams_order_no` varchar(512) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.pams_order_no',
  `galaxy_order_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.galaxy_order_no',
  `invoice_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.invoice_amount_exc_gst',
  `invoice_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.invoice_gst_amount',
  `invoice_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.invoice_amount_inc_gst',
  `ta_reference_no` varchar(1024) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.ta_reference_no',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.update_time',
  `commission_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.commission_amount_exc_gst',
  `commission_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.commission_gst_amount',
  `commission_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.commission_amount_inc_gst',
  `closing_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.closing_balance',
  `threshold` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.threshold',
  `opening_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.opening_balance',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.pams_customer_id',
  `account_book_flow_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.account_book_flow_id',
  `tax_invoice_or_credit_note_no` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.tax_invoice_or_credit_note_no',
  `admin_fee_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.admin_fee_exc_gst',
  `admin_fee_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.admin_fee_gst',
  `admin_fee_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.admin_fee_inc_gst',
  `trans_time` datetime COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.trans_time',
  `relation_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.relation_no',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.gst_rate',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BalanceDetailReportEW_TA 出湖表（_mf）';
