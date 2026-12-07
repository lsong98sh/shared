-- ---------------------------------------------------------------------------
-- key      : S008
-- job      : pams_generate_ticket_fct_tables_1.1.1
-- layer    : silver
-- target   : parms.silver_job_sit_dws_calculate_offer_qty_price_tmp3
-- columns  : 6  (由该条 SQL 的输出别名解析)
-- inferred : 2/6 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_calculate_offer_qty_price_tmp3 (
  `order_no` STRING COMMENT '',
  `offer_no` STRING COMMENT '',
  `plucode` STRING COMMENT 'TODO 类型待确认',
  `visualid` STRING COMMENT 'TODO 类型待确认',
  `calcu_offer_qty` STRING COMMENT 'TODO 类型待确认',
  `calcu_offer_unit_price` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
