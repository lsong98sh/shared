-- ---------------------------------------------------------------------------
-- key      : S007
-- job      : dtp_pams_agent_agent_buyer_created_tax_invoice_merge
-- layer    : silver
-- target   : parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge
-- columns  : 8  (由该条 SQL 的输出别名解析)
-- inferred : 5/8 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge (
  _col_unknown STRING COMMENT 'TODO 表达式无别名',
  `filename` STRING COMMENT '',
  _col_unknown STRING COMMENT 'TODO 表达式无别名',
  `ta_id` BIGINT COMMENT '',
  `ta_name` STRING COMMENT '',
  `account_id` BIGINT COMMENT '',
  `account_book_id` BIGINT COMMENT '',
  `transaction_date_` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
