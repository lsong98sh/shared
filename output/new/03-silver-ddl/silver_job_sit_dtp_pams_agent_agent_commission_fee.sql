-- ---------------------------------------------------------------------------
-- key      : S001
-- job      : PAMS_ACCOUNT_BOOK_FLOW_UPDATE
-- layer    : silver
-- target   : parms.silver_job_sit_dtp_pams_agent_agent_commission_fee
-- columns  : 20  (由该条 SQL 的输出别名解析)
-- inferred : 20/20 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dtp_pams_agent_agent_commission_fee (
  `id` BIGINT COMMENT '',
  `fee_id` STRING COMMENT '',
  `agent_id` STRING COMMENT '',
  `order_no` STRING COMMENT '',
  `commission_type` STRING COMMENT '',
  `commission_fee_amount` DECIMAL(13,2) COMMENT '',
  `commission_tax_amount` DECIMAL(13,2) COMMENT '',
  `commission_status` STRING COMMENT '',
  `commission_status_time` TIMESTAMP COMMENT '',
  `description` STRING COMMENT '',
  `create_time` TIMESTAMP COMMENT '',
  `tpl_id` STRING COMMENT '',
  `fee_start_date` TIMESTAMP COMMENT '',
  `fee_end_date` TIMESTAMP COMMENT '',
  `status` STRING COMMENT '',
  `status_time` TIMESTAMP COMMENT '',
  `report_file` STRING COMMENT '',
  `report_file_path` STRING COMMENT '',
  `calculation_cycle` STRING COMMENT '',
  `commission_gst_amount` DECIMAL(20,2) COMMENT ''

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
