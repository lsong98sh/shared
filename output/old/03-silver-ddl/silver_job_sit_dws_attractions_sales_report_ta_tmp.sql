-- ---------------------------------------------------------------------------
-- key      : S014
-- job      : pams_generate_attractions_pre_tables_2.2.2
-- layer    : silver
-- target   : parms.silver_job_sit_dws_attractions_sales_report_ta_tmp
-- columns  : 30  (由该条 SQL 的输出别名解析)
-- inferred : 19/30 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_attractions_sales_report_ta_tmp (
  `order_no` STRING COMMENT '',
  `offer_no` STRING COMMENT '',
  `fee_id` STRING COMMENT '',
  `trans_type` STRING COMMENT '',
  `trans_channel` STRING COMMENT '',
  `trans_status` STRING COMMENT '',
  `comments` STRING COMMENT '',
  `trans_time` TIMESTAMP COMMENT '',
  `payment_mode` STRING COMMENT '',
  `payment_time` TIMESTAMP COMMENT '',
  `create_by` STRING COMMENT '',
  `approve_by` STRING COMMENT '',
  `ta_id` BIGINT COMMENT '',
  `company_name` STRING COMMENT '',
  `trans_order_customer_ta_id` STRING COMMENT 'TODO 类型待确认',
  `ta_name` STRING COMMENT '',
  `main_ta_id` BIGINT COMMENT '',
  `country` STRING COMMENT '',
  `offer_name` STRING COMMENT '',
  `calcu_offer_qty` STRING COMMENT 'TODO 类型待确认',
  `calcu_offer_unit_price` STRING COMMENT 'TODO 类型待确认',
  `sum_numofpaxreal` STRING COMMENT 'TODO 类型待确认',
  `sum_product_qty` STRING COMMENT 'TODO 类型待确认',
  `gst_indicator` STRING COMMENT '',
  `rwsreferenceno` STRING COMMENT 'TODO 类型待确认',
  `package_flag` STRING COMMENT 'TODO 类型待确认',
  `park` STRING COMMENT 'TODO 类型待确认',
  `parkname` STRING COMMENT 'TODO 类型待确认',
  `sessiontime` STRING COMMENT 'TODO 类型待确认',
  `valid` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
