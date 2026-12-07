-- ---------------------------------------------------------------------------
-- key      : S015
-- job      : pams_generate_ticket_fct_tables_1.1.1
-- layer    : silver
-- target   : parms.silver_job_sit_fct_trans_order_offer_di
-- columns  : 7  (由该条 SQL 的输出别名解析)
-- inferred : 5/7 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_trans_order_offer_di (
  `order_no` STRING COMMENT '',
  `offer_id` BIGINT COMMENT '',
  `offer_no` STRING COMMENT '',
  `offer_qty` INT COMMENT '',
  `offer_basic_price` DECIMAL(8,2) COMMENT '',
  `attractiongrouptype` STRING COMMENT 'TODO 类型待确认',
  `numofpax` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
