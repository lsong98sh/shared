-- ---------------------------------------------------------------------------
-- key      : G015
-- job      : pams_report_BuyerCreatedTaxInvoiceReport
-- layer    : export
-- target   : bmereport.report_buyer_created_tax_invoice_mf
-- source   : 湖内 parms.gold_report_bmereport_report_buyer_created_tax_invoice
-- columns  : 23  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_buyer_created_tax_invoice_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.id',
  `type` varchar(32) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.type',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.pams_customer_id',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.people_soft_customer_id',
  `galaxy_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.galaxy_customer_id',
  `bci_tax_invoice_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.bci_tax_invoice_date',
  `bci_tax_invoice_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.bci_tax_invoice_month',
  `bci_tax_invoice_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.bci_tax_invoice_number',
  `pcc_date` datetime COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.pcc_date',
  `pcc_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.pcc_number',
  `gst_indicator` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.gst_indicator',
  `gst_code` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.gst_code',
  `total_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.total_amount_exc_gst',
  `total_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.total_gst_amount',
  `total_amount_inc_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.total_amount_inc_amount',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.update_time',
  `tax_invoice_or_credit_note_no` varchar(128) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.tax_invoice_or_credit_note_no',
  `tax_invoice_or_credit_note_date` datetime COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.tax_invoice_or_credit_note_date',
  `relation_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.relation_no',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.gst_rate',
  PRIMARY KEY (`id`, `bci_tax_invoice_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BuyerCreatedTaxInvoiceReport 出湖表（_mf）';
