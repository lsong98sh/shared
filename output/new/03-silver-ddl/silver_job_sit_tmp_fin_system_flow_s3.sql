-- ---------------------------------------------------------------------------
-- key      : S007
-- job      : pams_generate_finance_system_set
-- layer    : silver
-- target   : parms.silver_job_sit_tmp_fin_system_flow_s3
-- columns  : 19  (由该条 SQL 的输出别名解析)
-- inferred : 1/19 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_tmp_fin_system_flow_s3 (
  `flow_id` STRING COMMENT 'TODO 类型待确认',
  `account_book_id` BIGINT COMMENT '',
  `bt` STRING COMMENT 'TODO 类型待确认',
  `tt` STRING COMMENT 'TODO 类型待确认',
  `txn` STRING COMMENT 'TODO 类型待确认',
  `ref_raw` STRING COMMENT 'TODO 类型待确认',
  `ref` STRING COMMENT 'TODO 类型待确认',
  `fs_raw` STRING COMMENT 'TODO 类型待确认',
  `fs` STRING COMMENT 'TODO 类型待确认',
  `pid` STRING COMMENT 'TODO 类型待确认',
  `sid` STRING COMMENT 'TODO 类型待确认',
  `biz_date` STRING COMMENT 'TODO 类型待确认',
  `ctime` STRING COMMENT 'TODO 类型待确认',
  `id_sys` STRING COMMENT 'TODO 类型待确认',
  `base_rule` STRING COMMENT 'TODO 类型待确认',
  `is_ra` STRING COMMENT 'TODO 类型待确认',
  `mark_sys` STRING COMMENT 'TODO 类型待确认',
  `prev_mark` STRING COMMENT 'TODO 类型待确认',
  `next_mark` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
