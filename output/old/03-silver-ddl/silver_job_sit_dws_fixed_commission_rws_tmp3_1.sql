-- ---------------------------------------------------------------------------
-- key      : S017
-- job      : pams_generate_ticket_pre_tables_2.1.1
-- layer    : silver
-- target   : parms.silver_job_sit_dws_fixed_commission_rws_tmp3_1
-- columns  : 10  (由该条 SQL 的输出别名解析)
-- inferred : 9/10 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_fixed_commission_rws_tmp3_1 (
  `order_no` STRING COMMENT '',
  `offer_no` STRING COMMENT '',
  `inure_time` TIMESTAMP COMMENT '',
  `trans_type` STRING COMMENT '',
  `trans_channel` STRING COMMENT '',
  `trans_status` STRING COMMENT '',
  `comments` STRING COMMENT '',
  `trans_time` TIMESTAMP COMMENT '',
  `payment_mode` STRING COMMENT '',
  `valid` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
