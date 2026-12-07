-- ---------------------------------------------------------------------------
-- key      : S012
-- job      : pams_generate_acctbookflow_fct_tables_1.2
-- layer    : silver
-- target   : parms.silver_job_sit_pams_agent_commission_fee_amount_refund_tmp
-- columns  : 9  (由该条 SQL 的输出别名解析)
-- inferred : 9/9 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_pams_agent_commission_fee_amount_refund_tmp (
  `order_no` STRING COMMENT '',
  `trans_type` STRING COMMENT '',
  `relation_order_no` STRING COMMENT '',
  `commission_fee_amount` DECIMAL(13,2) COMMENT '',
  `commission_tax_amount` DECIMAL(13,2) COMMENT '',
  `commission_status_time` TIMESTAMP COMMENT '',
  `commission_status` STRING COMMENT '',
  `commission_type` STRING COMMENT '',
  `fee_id` STRING COMMENT ''

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
