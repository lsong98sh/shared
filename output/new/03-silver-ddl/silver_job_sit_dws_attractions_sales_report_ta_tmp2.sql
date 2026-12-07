-- ---------------------------------------------------------------------------
-- key      : S012
-- job      : pams_reports_attractions_sales_3.2
-- layer    : silver
-- target   : parms.silver_job_sit_dws_attractions_sales_report_ta_tmp2
-- columns  : 12  (由该条 SQL 的输出别名解析)
-- inferred : 10/12 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_attractions_sales_report_ta_tmp2 (
  `order_date_special_define` STRING COMMENT 'TODO 类型待确认',
  `source` STRING COMMENT '',
  `country_of_residence` STRING COMMENT '',
  `pams_booking_id` STRING COMMENT '',
  `galaxy_order_id` STRING COMMENT '',
  `order_status` STRING COMMENT '',
  `order_date` TIMESTAMP COMMENT '',
  `order_year` INT COMMENT '',
  `order_month` STRING COMMENT '',
  `order_week` STRING COMMENT '',
  `order_day` STRING COMMENT '',
  `valid` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
