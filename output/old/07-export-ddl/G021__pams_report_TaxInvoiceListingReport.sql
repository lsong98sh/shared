-- ---------------------------------------------------------------------------
-- key      : G021
-- job      : pams_report_TaxInvoiceListingReport
-- layer    : export
-- target   : bmereport.report_tax_invoice_mf
-- source   : 湖内 parms.gold_report_bmereport_report_tax_invoice
-- columns  : 30  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_tax_invoice_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_tax_invoice.id',
  `type` varchar(32) COMMENT 'gold gold_report_bmereport_report_tax_invoice.type',
  `category_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.category_type',
  `category_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.category_name',
  `customer_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.customer_group',
  `customer_group_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.customer_group_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_tax_invoice.customer_name',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.people_soft_customer_id',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.pams_customer_id',
  `galaxy_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.galaxy_customer_id',
  `invoice_date` datetime COMMENT 'gold gold_report_bmereport_report_tax_invoice.invoice_date',
  `invoice_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.invoice_number',
  `item_description` text COMMENT 'gold gold_report_bmereport_report_tax_invoice.item_description',
  `gst_code` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.gst_code',
  `invoice_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.invoice_amount_exc_gst',
  `gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.gst_amount',
  `invoice_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.invoice_amount_inc_gst',
  `payment_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice.payment_date',
  `payment_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice.payment_month',
  `payment_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_tax_invoice.payment_type',
  `payment_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.payment_id',
  `payment_reference_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.payment_reference_id',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_tax_invoice.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice.update_time',
  `incentive_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.incentive_amount_exc_gst',
  `incentive_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.incentive_gst_amount',
  `incentive_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.incentive_amount_inc_gst',
  `account_book_flow_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_tax_invoice.account_book_flow_id',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_tax_invoice.gst_rate',
  PRIMARY KEY (`id`, `payment_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_TaxInvoiceListingReport 出湖表（_mf）';
