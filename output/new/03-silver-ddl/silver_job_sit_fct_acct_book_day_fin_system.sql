-- ---------------------------------------------------------------------------
-- key      : S007
-- job      : pams_generate_finance_system_set
-- layer    : silver
-- target   : parms.silver_job_sit_fct_acct_book_day_fin_system
-- columns  : 2  (由该条 SQL 的输出别名解析)
-- inferred : 1/2 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_acct_book_day_fin_system (
  `start_date` STRING COMMENT 'TODO 类型待确认',
  `end_date` DATE COMMENT ''

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
