-- ---------------------------------------------------------------------------
-- key      : S005
-- job      : pams_generate_attractions_pre_tables_2.2.1
-- layer    : silver
-- target   : parms.silver_job_sit_dws_attractions_sales_report_rws_tmp2
-- columns  : 11  (由该条 SQL 的输出别名解析)
-- inferred : 7/11 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_attractions_sales_report_rws_tmp2 (
  `order_no` STRING COMMENT '',
  `offer_id` BIGINT COMMENT '',
  `offer_no` STRING COMMENT '',
  `offer_name` STRING COMMENT '',
  `offer_qty` INT COMMENT '',
  `offer_price` DECIMAL(20,2) COMMENT '',
  `offer_unit_price` DECIMAL(20,2) COMMENT '',
  `sum_fee_net_amount` STRING COMMENT 'TODO 类型待确认',
  `sum_tax_amount` STRING COMMENT 'TODO 类型待确认',
  `sum_commission_fee_amount` STRING COMMENT 'TODO 类型待确认',
  `sum_commission_tax_amount` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
