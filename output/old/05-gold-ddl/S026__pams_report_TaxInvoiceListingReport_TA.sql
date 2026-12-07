-- ---------------------------------------------------------------------------
-- key      : S026
-- job      : pams_reports_balance_ta_report_3.7
-- layer    : gold
-- target   : parms.gold_report_bmereport_report_tax_invoice_ta
-- source   : MySQL 契约 bmereport.report_tax_invoice_ta  (24 列)
-- consumed by: pams_report_TaxInvoiceListingReport_TA（出湖作业，见 08-export-jobs）
-- note     : 列名列序与 MySQL 契约逐字一致；无 PK / 无自增（Delta 不强制）
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.gold_report_bmereport_report_tax_invoice_ta (
  `id` BIGINT COMMENT '契约类型 bigint(20)',
  `invoice_date` TIMESTAMP COMMENT '契约类型 datetime',
  `invoice_number` STRING COMMENT '契约类型 varchar(64)',
  `invoice_amount_exc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `invoice_amount_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `payment_date` TIMESTAMP COMMENT '契约类型 datetime',
  `payment_month` INT COMMENT '契约类型 int(6)',
  `payment_type` STRING COMMENT '契约类型 varchar(32)',
  `payment_id` STRING COMMENT '契约类型 varchar(64)',
  `payment_reference_id` STRING COMMENT '契约类型 varchar(64)',
  `main_ta_id` BIGINT COMMENT '契约类型 bigint(12)',
  `create_time` TIMESTAMP COMMENT '契约类型 datetime',
  `update_time` TIMESTAMP COMMENT '契约类型 datetime',
  `customer_name` STRING COMMENT '契约类型 varchar(128)',
  `pams_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `type` STRING COMMENT '契约类型 varchar(32)',
  `item_description` STRING COMMENT '契约类型 text',
  `gst_code` STRING COMMENT '契约类型 varchar(64)',
  `incentive_amount_exc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `incentive_gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `incentive_amount_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `account_book_flow_id` BIGINT COMMENT '契约类型 bigint(12)',
  `gst_rate` STRING COMMENT '契约类型 varchar(10)'
) USING DELTA
COMMENT 'pams_report_TaxInvoiceListingReport_TA -> bmereport.report_tax_invoice_ta_mf'
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
