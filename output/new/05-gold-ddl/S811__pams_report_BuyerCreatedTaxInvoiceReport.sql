-- ---------------------------------------------------------------------------
-- key      : S811
-- job      : pams_reports_balance_report_3.3.2
-- layer    : gold
-- target   : parms.gold_report_bmereport_report_buyer_created_tax_invoice
-- source   : MySQL 契约 bmereport.report_buyer_created_tax_invoice  (23 列)
-- consumed by: pams_report_BuyerCreatedTaxInvoiceReport（出湖作业，见 08-export-jobs）
-- note     : 列名列序与 MySQL 契约逐字一致；无 PK / 无自增（Delta 不强制）
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.gold_report_bmereport_report_buyer_created_tax_invoice (
  `id` BIGINT COMMENT '契约类型 bigint(20)',
  `type` STRING COMMENT '契约类型 varchar(32)',
  `customer_name` STRING COMMENT '契约类型 varchar(128)',
  `pams_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `people_soft_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `galaxy_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `bci_tax_invoice_date` TIMESTAMP COMMENT '契约类型 datetime',
  `bci_tax_invoice_month` INT COMMENT '契约类型 int(6)',
  `bci_tax_invoice_number` STRING COMMENT '契约类型 varchar(64)',
  `pcc_date` TIMESTAMP COMMENT '契约类型 datetime',
  `pcc_number` STRING COMMENT '契约类型 varchar(64)',
  `gst_indicator` STRING COMMENT '契约类型 varchar(64)',
  `gst_code` STRING COMMENT '契约类型 varchar(64)',
  `total_amount_exc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `total_gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `total_amount_inc_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `main_ta_id` BIGINT COMMENT '契约类型 bigint(12)',
  `create_time` TIMESTAMP COMMENT '契约类型 datetime',
  `update_time` TIMESTAMP COMMENT '契约类型 datetime',
  `tax_invoice_or_credit_note_no` STRING COMMENT '契约类型 varchar(128)',
  `tax_invoice_or_credit_note_date` TIMESTAMP COMMENT '契约类型 datetime',
  `relation_no` STRING COMMENT '契约类型 varchar(32)',
  `gst_rate` STRING COMMENT '契约类型 varchar(10)'
) USING DELTA
COMMENT 'pams_report_BuyerCreatedTaxInvoiceReport -> bmereport.report_buyer_created_tax_invoice_mf'
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
