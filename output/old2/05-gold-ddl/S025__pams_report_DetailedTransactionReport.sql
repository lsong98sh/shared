-- ---------------------------------------------------------------------------
-- key      : S025
-- job      : pams_reports_balance_report_3.3.2
-- layer    : gold
-- target   : parms.gold_report_bmereport_report_detail_transaction
-- source   : MySQL 契约 bmereport.report_detail_transaction  (40 列)
-- consumed by: pams_report_DetailedTransactionReport（出湖作业，见 08-export-jobs）
-- note     : 列名列序与 MySQL 契约逐字一致；无 PK / 无自增（Delta 不强制）
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.gold_report_bmereport_report_detail_transaction (
  `id` BIGINT COMMENT '契约类型 bigint(20)',
  `transaction_date` TIMESTAMP COMMENT '契约类型 datetime',
  `transaction_month` INT COMMENT '契约类型 int(6)',
  `invoice_date` TIMESTAMP COMMENT '契约类型 datetime',
  `transaction_type` STRING COMMENT '契约类型 varchar(64)',
  `category_type` STRING COMMENT '契约类型 varchar(64)',
  `category_name` STRING COMMENT '契约类型 varchar(64)',
  `customer_group` STRING COMMENT '契约类型 varchar(64)',
  `customer_group_name` STRING COMMENT '契约类型 varchar(64)',
  `customer_name` STRING COMMENT '契约类型 varchar(128)',
  `people_soft_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `pams_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `galaxy_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `invoice_no` STRING COMMENT '契约类型 varchar(64)',
  `pams_order_no` STRING COMMENT '契约类型 varchar(64)',
  `invoice_amount_exc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `invoice_amount_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `currency` STRING COMMENT '契约类型 varchar(32)',
  `ta_reference_no` STRING COMMENT '契约类型 varchar(1024)',
  `fixed_comm_exc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `fixed_comm_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `fixed_comm_gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `payment_reference_id` STRING COMMENT '契约类型 varchar(64)',
  `main_ta_id` BIGINT COMMENT '契约类型 bigint(12)',
  `create_time` TIMESTAMP COMMENT '契约类型 datetime',
  `update_time` TIMESTAMP COMMENT '契约类型 datetime',
  `commission_discounted_name` STRING COMMENT '契约类型 varchar(32)',
  `cc_type` STRING COMMENT '契约类型 varchar(32)',
  `bci_pcc_no` STRING COMMENT '契约类型 varchar(32)',
  `payment_mode` STRING COMMENT '契约类型 varchar(32)',
  `account_book_flow_id` BIGINT COMMENT '契约类型 bigint(12)',
  `ccp` STRING COMMENT '契约类型 varchar(128)',
  `tax_invoice_or_credit_note_no` STRING COMMENT '契约类型 varchar(128)',
  `admin_fee_exc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `admin_fee_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `admin_fee_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `trans_time` TIMESTAMP COMMENT '契约类型 datetime',
  `relation_no` STRING COMMENT '契约类型 varchar(32)',
  `gst_rate` STRING COMMENT '契约类型 varchar(10)'
) USING DELTA
COMMENT 'pams_report_DetailedTransactionReport -> bmereport.report_detail_transaction_mf'
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
