-- ---------------------------------------------------------------------------
-- key      : S016
-- job      : pams_reports_fixed_commission_3.1
-- layer    : silver
-- target   : parms.silver_job_sit_dws_sales_incentive_report
-- columns  : 38  (由该条 SQL 的输出别名解析)
-- inferred : 38/38 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_sales_incentive_report (
  `source` STRING COMMENT '',
  `country_of_residence` STRING COMMENT '',
  `ta_market` STRING COMMENT '',
  `ta_market_name` STRING COMMENT '',
  `customer_name` STRING COMMENT '',
  `customer_id` STRING COMMENT '',
  `galaxy_customer_id` STRING COMMENT '',
  `plu` STRING COMMENT '',
  `plu_description` STRING COMMENT '',
  `offer_code` STRING COMMENT '',
  `item_description` STRING COMMENT '',
  `pams_booking_id` STRING COMMENT '',
  `galaxy_order_id` STRING COMMENT '',
  `theme_park` STRING COMMENT '',
  `visit_year` INT COMMENT '',
  `visit_month` STRING COMMENT '',
  `visit_start_date` TIMESTAMP COMMENT '',
  `show_time` TIMESTAMP COMMENT '',
  `order_open_year` INT COMMENT '',
  `order_open_month` STRING COMMENT '',
  `order_int_month` INT COMMENT '',
  `order_open_date` TIMESTAMP COMMENT '',
  `order_status` STRING COMMENT '',
  `age_group` STRING COMMENT '',
  `quantity_ordered` INT COMMENT '',
  `ticket_price` DECIMAL(20,2) COMMENT '',
  `total_amount` DECIMAL(20,2) COMMENT '',
  `account_manager` STRING COMMENT '',
  `main_ta_id` BIGINT COMMENT '',
  `create_time` TIMESTAMP COMMENT '',
  `update_time` TIMESTAMP COMMENT '',
  `sub_customer_name` STRING COMMENT '',
  `sub_customer_id` STRING COMMENT '',
  `offer_name` STRING COMMENT '',
  `incentive_scheme_name` STRING COMMENT '',
  `order_type` STRING COMMENT '',
  `offer_quantity_ordered` INT COMMENT '',
  `theme_park_name` STRING COMMENT ''

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
