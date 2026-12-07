-- ---------------------------------------------------------------------------
-- key      : S011
-- job      : pams_generate_ticket_pre_tables_2.1.2
-- layer    : silver
-- target   : parms.silver_job_sit_dws_fixed_commission_rws_tmp7
-- columns  : 5  (由该条 SQL 的输出别名解析)
-- inferred : 4/5 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_fixed_commission_rws_tmp7 (
  `order_no` STRING COMMENT '',
  `offer_no` STRING COMMENT '',
  `fee_id` STRING COMMENT '',
  `offer_price` DECIMAL(20,2) COMMENT '',
  `sum_offer_qty` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
