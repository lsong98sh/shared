-- ---------------------------------------------------------------------------
-- key      : S012
-- job      : pams_generate_acctbookflow_fct_tables_1.2
-- layer    : silver
-- target   : parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
-- columns  : 5  (由该条 SQL 的输出别名解析)
-- inferred : 5/5 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp (
  `order_no` STRING COMMENT '',
  `create_time` TIMESTAMP COMMENT '',
  `gst_rate` STRING COMMENT '',
  `start_time` TIMESTAMP COMMENT '',
  `end_time` TIMESTAMP COMMENT ''

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
