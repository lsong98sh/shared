-- ---------------------------------------------------------------------------
-- key      : S004
-- job      : pams_generate_acctbookflow_fct_tables_1.2
-- layer    : silver
-- target   : parms.silver_job_sit_fct_agent_buyer_created_tax_invoice_di
-- columns  : 28  (由该条 SQL 的输出别名解析)
-- inferred : 23/28 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_agent_buyer_created_tax_invoice_di (
  `filename` STRING COMMENT '',
  _col_unknown STRING COMMENT 'TODO 表达式无别名',
  `ta_id` BIGINT COMMENT '',
  `account_book_id` BIGINT COMMENT '',
  `account_book_type` STRING COMMENT '',
  `tran_type` STRING COMMENT '',
  `gst_amount` DECIMAL(20,2) COMMENT '',
  `bef_gst_amount` DECIMAL(23,2) COMMENT '',
  `charge` DECIMAL(23,2) COMMENT '',
  `create_time` TIMESTAMP COMMENT '',
  `peoplesoft_ewallet_id` STRING COMMENT '',
  `peoplesoft_ar_account_id` STRING COMMENT '',
  `galaxy_ewallet` STRING COMMENT '',
  `galaxy_ar_credit` STRING COMMENT '',
  `company_name` STRING COMMENT '',
  `gst_reg_no` STRING COMMENT '',
  `tax_invoice_or_credit_note_no` STRING COMMENT '',
  `tax_invice_or_credit_note_date` STRING COMMENT 'TODO 类型待确认',
  `snapp_ewallet` STRING COMMENT '',
  `snapp_ar_credit` STRING COMMENT '',
  `product_chanel` STRING COMMENT '',
  `source_system` STRING COMMENT '',
  `sap_customer_id` STRING COMMENT 'TODO 类型待确认',
  `commission_invoice_no` STRING COMMENT '',
  `fliptopup_invoice_no` STRING COMMENT '',
  `invoice_id` STRING COMMENT 'TODO 类型待确认',
  `invoice_fee_amount` DECIMAL(23,2) COMMENT '',
  `invoice_gst_rate` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
