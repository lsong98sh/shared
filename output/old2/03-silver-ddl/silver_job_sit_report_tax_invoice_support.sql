-- ---------------------------------------------------------------------------
-- key      : S030
-- job      : report_tax_invoice_support
-- layer    : silver
-- target   : parms.silver_job_sit_report_tax_invoice_support
-- columns  : 33  (由该条 SQL 的输出别名解析)
-- inferred : 29/33 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_report_tax_invoice_support (
  `type` STRING COMMENT '',
  `customer_name` STRING COMMENT '',
  `customer_group` STRING COMMENT '',
  `customer_group_name` STRING COMMENT '',
  `category_type` STRING COMMENT '',
  `category_name` STRING COMMENT '',
  `people_soft_customer_id` STRING COMMENT '',
  `pams_customer_id` STRING COMMENT '',
  `galaxy_customer_id` STRING COMMENT '',
  `invoice_date` TIMESTAMP COMMENT '',
  `invoice_number` STRING COMMENT '',
  `item_description` STRING COMMENT '',
  `gst_code` STRING COMMENT '',
  `invoice_amount_exc_gst` DECIMAL(20,2) COMMENT '',
  `gst_amount` DECIMAL(20,2) COMMENT '',
  `invoice_amount_inc_gst` DECIMAL(20,2) COMMENT '',
  `payment_date` TIMESTAMP COMMENT '',
  `payment_month` INT COMMENT '',
  `payment_type` STRING COMMENT '',
  `payment_id` STRING COMMENT '',
  `payment_reference_id` STRING COMMENT '',
  `main_ta_id` BIGINT COMMENT '',
  `create_time` TIMESTAMP COMMENT '',
  `update_time` TIMESTAMP COMMENT '',
  `incentive_amount_exc_gst` DECIMAL(20,2) COMMENT '',
  `incentive_gst_amount` DECIMAL(20,2) COMMENT '',
  `incentive_amount_inc_gst` DECIMAL(20,2) COMMENT '',
  `account_book_flow_id` BIGINT COMMENT '',
  `tax_invoice_number` STRING COMMENT 'TODO 类型待确认',
  `admin_fee` STRING COMMENT 'TODO 类型待确认',
  `admin_fee_before_gst` STRING COMMENT 'TODO 类型待确认',
  `admin_fee_gst_amount` STRING COMMENT 'TODO 类型待确认',
  `source_system` STRING COMMENT ''

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
