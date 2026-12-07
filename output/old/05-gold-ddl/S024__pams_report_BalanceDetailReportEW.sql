-- ---------------------------------------------------------------------------
-- key      : S024
-- job      : pams_reports_balance_report_3.3.1
-- layer    : gold
-- target   : parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail
-- source   : MySQL 契约 bmereport.report_ta_ewallet_account_balance_detail  (37 列)
-- consumed by: pams_report_BalanceDetailReportEW（出湖作业，见 08-export-jobs）
-- note     : 列名列序与 MySQL 契约逐字一致；无 PK / 无自增（Delta 不强制）
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail (
  `id` BIGINT COMMENT '契约类型 bigint(20)',
  `transaction_date` TIMESTAMP COMMENT '契约类型 datetime',
  `transaction_month` INT COMMENT '契约类型 int(6)',
  `category_type` STRING COMMENT '契约类型 varchar(64)',
  `category_name` STRING COMMENT '契约类型 varchar(64)',
  `customer_group` STRING COMMENT '契约类型 varchar(64)',
  `customer_group_name` STRING COMMENT '契约类型 varchar(64)',
  `customer_name` STRING COMMENT '契约类型 varchar(128)',
  `people_soft_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `pams_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `galaxy_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `transaction_type` STRING COMMENT '契约类型 varchar(64)',
  `invoice_date` TIMESTAMP COMMENT '契约类型 datetime',
  `invoice_number` STRING COMMENT '契约类型 varchar(64)',
  `pams_order_no` STRING COMMENT '契约类型 varchar(512)',
  `galaxy_order_no` STRING COMMENT '契约类型 varchar(64)',
  `invoice_amount_exc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `invoice_gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `invoice_amount_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `ta_reference_no` STRING COMMENT '契约类型 varchar(1024)',
  `main_ta_id` BIGINT COMMENT '契约类型 bigint(12)',
  `create_time` TIMESTAMP COMMENT '契约类型 datetime',
  `update_time` TIMESTAMP COMMENT '契约类型 datetime',
  `commission_amount_exc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `commission_gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `commission_amount_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `closing_balance` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `threshold` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `opening_balance` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `account_book_flow_id` BIGINT COMMENT '契约类型 bigint(12)',
  `tax_invoice_or_credit_note_no` STRING COMMENT '契约类型 varchar(128)',
  `admin_fee_exc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `admin_fee_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `admin_fee_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `trans_time` TIMESTAMP COMMENT '契约类型 datetime',
  `relation_no` STRING COMMENT '契约类型 varchar(32)',
  `gst_rate` STRING COMMENT '契约类型 varchar(10)'
) USING DELTA
COMMENT 'pams_report_BalanceDetailReportEW -> bmereport.report_ta_ewallet_account_balance_detail_mf'
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
