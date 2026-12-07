-- ---------------------------------------------------------------------------
-- key      : S024
-- job      : pams_reports_balance_report_3.3.1
-- layer    : gold
-- target   : parms.gold_report_bmereport_report_ta_ar_account_balance_summary
-- source   : MySQL 契约 bmereport.report_ta_ar_account_balance_summary  (20 列)
-- consumed by: pams_report_BalanceSummaryReportAR（出湖作业，见 08-export-jobs）
-- note     : 列名列序与 MySQL 契约逐字一致；无 PK / 无自增（Delta 不强制）
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.gold_report_bmereport_report_ta_ar_account_balance_summary (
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
  `opening_balance` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `payment` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `utilized_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `closing_balance` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `threshold` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `credit_limit` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `main_ta_id` BIGINT COMMENT '契约类型 bigint(12)',
  `create_time` TIMESTAMP COMMENT '契约类型 datetime',
  `update_time` TIMESTAMP COMMENT '契约类型 datetime',
  `sales_update` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)'
) USING DELTA
COMMENT 'pams_report_BalanceSummaryReportAR -> bmereport.report_ta_ar_account_balance_summary_mf'
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
