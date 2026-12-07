-- ---------------------------------------------------------------------------
-- key      : S018
-- job      : pams_generate_ticket_pre_tables_2.1.2
-- layer    : silver
-- target   : parms.silver_job_sit_dws_sales_incentive_report_tmp
-- columns  : 34  (由该条 SQL 的输出别名解析)
-- inferred : 24/34 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_sales_incentive_report_tmp (
  `order_no` STRING COMMENT '',
  `offer_no` STRING COMMENT '',
  `visualid` STRING COMMENT 'TODO 类型待确认',
  `product_basic_price` DECIMAL(8,2) COMMENT '',
  `product_qty` INT COMMENT '',
  `inure_time` TIMESTAMP COMMENT '',
  `trans_type` STRING COMMENT '',
  `trans_channel` STRING COMMENT '',
  `trans_status` STRING COMMENT '',
  `comments` STRING COMMENT '',
  `trans_time` TIMESTAMP COMMENT '',
  `trans_fee` DECIMAL(8,2) COMMENT '',
  `payment_mode` STRING COMMENT '',
  `trans_order_customer_ta_id` STRING COMMENT 'TODO 类型待确认',
  `ta_name` STRING COMMENT '',
  `main_ta_id` BIGINT COMMENT '',
  `country` STRING COMMENT '',
  `offer_name` STRING COMMENT '',
  `peoplesoft_ar_account_id` STRING COMMENT '',
  `agent_ta_mapping_ta_id` STRING COMMENT 'TODO 类型待确认',
  `ta_id` BIGINT COMMENT '',
  `market` STRING COMMENT '',
  `sales_person` STRING COMMENT '',
  `company_name` STRING COMMENT '',
  `customer_group` STRING COMMENT '',
  `category` STRING COMMENT '',
  `galaxy_customer_id` STRING COMMENT '',
  `plucode` STRING COMMENT 'TODO 类型待确认',
  `rwsreferenceno` STRING COMMENT 'TODO 类型待确认',
  `pludescription` STRING COMMENT 'TODO 类型待确认',
  `park` STRING COMMENT 'TODO 类型待确认',
  `parkname` STRING COMMENT 'TODO 类型待确认',
  `sessiontime` STRING COMMENT 'TODO 类型待确认',
  `valid` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
