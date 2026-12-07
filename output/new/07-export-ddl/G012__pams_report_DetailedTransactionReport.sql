-- ---------------------------------------------------------------------------
-- key      : G012
-- job      : pams_report_DetailedTransactionReport
-- layer    : export
-- target   : bmereport.report_detail_transaction_mf
-- source   : 湖内 parms.gold_report_bmereport_report_detail_transaction
-- columns  : 40  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_detail_transaction_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_detail_transaction.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_detail_transaction.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_detail_transaction.transaction_month',
  `invoice_date` datetime COMMENT 'gold gold_report_bmereport_report_detail_transaction.invoice_date',
  `transaction_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.transaction_type',
  `category_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.category_type',
  `category_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.category_name',
  `customer_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.customer_group',
  `customer_group_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.customer_group_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_detail_transaction.customer_name',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.people_soft_customer_id',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.pams_customer_id',
  `galaxy_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.galaxy_customer_id',
  `invoice_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.invoice_no',
  `pams_order_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.pams_order_no',
  `invoice_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.invoice_amount_exc_gst',
  `gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.gst_amount',
  `invoice_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.invoice_amount_inc_gst',
  `currency` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.currency',
  `ta_reference_no` varchar(1024) COMMENT 'gold gold_report_bmereport_report_detail_transaction.ta_reference_no',
  `fixed_comm_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.fixed_comm_exc_gst',
  `fixed_comm_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.fixed_comm_inc_gst',
  `fixed_comm_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.fixed_comm_gst_amount',
  `payment_reference_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.payment_reference_id',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_detail_transaction.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_detail_transaction.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_detail_transaction.update_time',
  `commission_discounted_name` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.commission_discounted_name',
  `cc_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.cc_type',
  `bci_pcc_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.bci_pcc_no',
  `payment_mode` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.payment_mode',
  `account_book_flow_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_detail_transaction.account_book_flow_id',
  `ccp` varchar(128) COMMENT 'gold gold_report_bmereport_report_detail_transaction.ccp',
  `tax_invoice_or_credit_note_no` varchar(128) COMMENT 'gold gold_report_bmereport_report_detail_transaction.tax_invoice_or_credit_note_no',
  `admin_fee_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.admin_fee_exc_gst',
  `admin_fee_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.admin_fee_gst',
  `admin_fee_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.admin_fee_inc_gst',
  `trans_time` datetime COMMENT 'gold gold_report_bmereport_report_detail_transaction.trans_time',
  `relation_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.relation_no',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_detail_transaction.gst_rate',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_DetailedTransactionReport 出湖表（_mf）';
