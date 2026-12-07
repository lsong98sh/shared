-- ---------------------------------------------------------------------------
-- key      : S001
-- job      : PAMS_ACCOUNT_BOOK_FLOW_UPDATE
-- layer    : silver
-- target   : parms.silver_job_sit_dtp_pams_agent_account_book_flow
-- columns  : 32  (由该条 SQL 的输出别名解析)
-- inferred : 32/32 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dtp_pams_agent_account_book_flow (
  `account_book_flow_id` BIGINT COMMENT '',
  `account_book_id` BIGINT COMMENT '',
  `account_book_type` STRING COMMENT '',
  `account_id` BIGINT COMMENT '',
  `transaction_id` STRING COMMENT '',
  `tran_type` STRING COMMENT '',
  `reference_no` STRING COMMENT '',
  `galaxy_order_no` STRING COMMENT '',
  `ta_reference_no` STRING COMMENT '',
  `pre_balance` DECIMAL(23,2) COMMENT '',
  `cur_balance` DECIMAL(23,2) COMMENT '',
  `charge` DECIMAL(23,2) COMMENT '',
  `flow` INT COMMENT '',
  `gst_amount` DECIMAL(20,2) COMMENT '',
  `bef_gst_amount` DECIMAL(23,2) COMMENT '',
  `tax_ratio` DECIMAL(5,4) COMMENT '',
  `invoice_no` STRING COMMENT '',
  `source_transaction_id` STRING COMMENT '',
  `source_transaction_time` TIMESTAMP COMMENT '',
  `source_transaction_desc` STRING COMMENT '',
  `source_system` STRING COMMENT '',
  `remark` STRING COMMENT '',
  `status` STRING COMMENT '',
  `status_time` TIMESTAMP COMMENT '',
  `create_time` TIMESTAMP COMMENT '',
  `update_time` TIMESTAMP COMMENT '',
  `creator` STRING COMMENT '',
  `updater` STRING COMMENT '',
  `source_invoice_no` STRING COMMENT '',
  `source_account_book_id` STRING COMMENT '',
  `sap_source_account_book_id` STRING COMMENT '',
  `finance_system` STRING COMMENT ''

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
