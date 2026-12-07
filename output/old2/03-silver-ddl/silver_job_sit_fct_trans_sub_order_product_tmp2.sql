-- ---------------------------------------------------------------------------
-- key      : S015
-- job      : pams_generate_ticket_fct_tables_1.1.1
-- layer    : silver
-- target   : parms.silver_job_sit_fct_trans_sub_order_product_tmp2
-- columns  : 3  (由该条 SQL 的输出别名解析)
-- inferred : 2/3 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_trans_sub_order_product_tmp2 (
  `order_no` STRING COMMENT '',
  `vidrefundgroup` STRING COMMENT 'TODO 类型待确认',
  `offer_price` DECIMAL(20,2) COMMENT ''

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
