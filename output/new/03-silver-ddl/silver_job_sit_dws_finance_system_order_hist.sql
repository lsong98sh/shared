-- ---------------------------------------------------------------------------
-- key      : S007
-- job      : pams_generate_finance_system_set
-- layer    : silver
-- target   : parms.silver_job_sit_dws_finance_system_order_hist
-- columns  : 11  (由该条 SQL 的输出别名解析)
-- inferred : 1/11 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_finance_system_order_hist (
  `reference_no` STRING COMMENT '',
  `order_trans_date` STRING COMMENT 'TODO 类型待确认',
  `has_psft` STRING COMMENT 'TODO 类型待确认',
  `has_sap` STRING COMMENT 'TODO 类型待确认',
  `fin_system_rule` STRING COMMENT 'TODO 类型待确认',
  `source_flow_rule` STRING COMMENT 'TODO 类型待确认',
  `source_flow_id` STRING COMMENT 'TODO 类型待确认',
  `source_flow_account_book_type` STRING COMMENT 'TODO 类型待确认',
  `psft_id` STRING COMMENT 'TODO 类型待确认',
  `sap_id` STRING COMMENT 'TODO 类型待确认',
  `sap_id_is_pending` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
