-- ---------------------------------------------------------------------------
-- key      : S815
-- job      : pams_reports_balance_report_3.3.2
-- layer    : gold
-- target   : parms.gold_report_bmereport_report_tax_invoice
-- source   : MySQL 契约 bmereport.report_tax_invoice  (30 列)
-- consumed by: pams_report_TaxInvoiceListingReport（出湖作业，见 08-export-jobs）
-- note     : 列名列序与 MySQL 契约逐字一致；无 PK / 无自增（Delta 不强制）
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.gold_report_bmereport_report_tax_invoice (
  `id` BIGINT COMMENT '契约类型 bigint(20)',
  `type` STRING COMMENT '契约类型 varchar(32)',
  `category_type` STRING COMMENT '契约类型 varchar(64)',
  `category_name` STRING COMMENT '契约类型 varchar(64)',
  `customer_group` STRING COMMENT '契约类型 varchar(64)',
  `customer_group_name` STRING COMMENT '契约类型 varchar(64)',
  `customer_name` STRING COMMENT '契约类型 varchar(128)',
  `people_soft_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `pams_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `galaxy_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `invoice_date` TIMESTAMP COMMENT '契约类型 datetime',
  `invoice_number` STRING COMMENT '契约类型 varchar(64)',
  `item_description` STRING COMMENT '契约类型 text',
  `gst_code` STRING COMMENT '契约类型 varchar(64)',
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
  `incentive_amount_exc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `incentive_gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `incentive_amount_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `account_book_flow_id` BIGINT COMMENT '契约类型 bigint(12)',
  `gst_rate` STRING COMMENT '契约类型 varchar(10)'
) USING DELTA
COMMENT 'pams_report_TaxInvoiceListingReport -> bmereport.report_tax_invoice_mf'
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
