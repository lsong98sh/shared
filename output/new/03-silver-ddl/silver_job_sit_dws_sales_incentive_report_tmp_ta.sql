-- ---------------------------------------------------------------------------
-- key      : S011
-- job      : pams_generate_ticket_pre_tables_2.1.2
-- layer    : silver
-- target   : parms.silver_job_sit_dws_sales_incentive_report_tmp_ta
-- columns  : 21  (由该条 SQL 的输出别名解析)
-- inferred : 14/21 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_sales_incentive_report_tmp_ta (
  `order_no` STRING COMMENT '',
  `product_basic_price` DECIMAL(8,2) COMMENT '',
  `sum_product_qty` STRING COMMENT 'TODO 类型待确认',
  `inure_time` TIMESTAMP COMMENT '',
  `trans_type` STRING COMMENT '',
  `trans_channel` STRING COMMENT '',
  `trans_status` STRING COMMENT '',
  `comments` STRING COMMENT '',
  `trans_time` TIMESTAMP COMMENT '',
  `main_ta_id` BIGINT COMMENT '',
  `country` STRING COMMENT '',
  `company_name` STRING COMMENT '',
  `ta_id` BIGINT COMMENT '',
  `offer_name` STRING COMMENT '',
  `order_source_channel` STRING COMMENT 'TODO 类型待确认',
  `galaxy_customer_id` STRING COMMENT '',
  `rwsreferenceno` STRING COMMENT 'TODO 类型待确认',
  `park` STRING COMMENT 'TODO 类型待确认',
  `parkname` STRING COMMENT 'TODO 类型待确认',
  `sessiontime` STRING COMMENT 'TODO 类型待确认',
  `valid` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
