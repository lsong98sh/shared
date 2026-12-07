-- ---------------------------------------------------------------------------
-- key      : G022
-- job      : pams_report_TaxInvoiceListingReport_TA
-- layer    : export
-- target   : bmereport.report_tax_invoice_ta_mf
-- source   : 湖内 parms.gold_report_bmereport_report_tax_invoice_ta
-- columns  : 24  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_tax_invoice_ta_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.id',
  `invoice_date` datetime COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.invoice_date',
  `invoice_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.invoice_number',
  `invoice_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.invoice_amount_exc_gst',
  `gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.gst_amount',
  `invoice_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.invoice_amount_inc_gst',
  `payment_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.payment_date',
  `payment_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.payment_month',
  `payment_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.payment_type',
  `payment_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.payment_id',
  `payment_reference_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.payment_reference_id',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.update_time',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.pams_customer_id',
  `type` varchar(32) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.type',
  `item_description` text COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.item_description',
  `gst_code` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.gst_code',
  `incentive_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.incentive_amount_exc_gst',
  `incentive_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.incentive_gst_amount',
  `incentive_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.incentive_amount_inc_gst',
  `account_book_flow_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.account_book_flow_id',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.gst_rate',
  PRIMARY KEY (`id`, `payment_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_TaxInvoiceListingReport_TA 出湖表（_mf）';
