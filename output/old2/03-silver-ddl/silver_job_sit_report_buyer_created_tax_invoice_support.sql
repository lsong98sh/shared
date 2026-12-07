-- ---------------------------------------------------------------------------
-- key      : S028
-- job      : report_buyer_created_tax_invoice_support
-- layer    : silver
-- target   : parms.silver_job_sit_report_buyer_created_tax_invoice_support
-- columns  : 22  (由该条 SQL 的输出别名解析)
-- inferred : 22/22 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_report_buyer_created_tax_invoice_support (
  `type` STRING COMMENT '',
  `customer_name` STRING COMMENT '',
  `pams_customer_id` STRING COMMENT '',
  `people_soft_customer_id` STRING COMMENT '',
  `galaxy_customer_id` STRING COMMENT '',
  `bci_tax_invoice_date` TIMESTAMP COMMENT '',
  `bci_tax_invoice_month` INT COMMENT '',
  `bci_tax_invoice_number` STRING COMMENT '',
  `pcc_date` TIMESTAMP COMMENT '',
  `pcc_number` STRING COMMENT '',
  `gst_indicator` STRING COMMENT '',
  `gst_code` STRING COMMENT '',
  `total_amount_exc_gst` DECIMAL(20,2) COMMENT '',
  `total_gst_amount` DECIMAL(20,2) COMMENT '',
  `total_amount_inc_amount` DECIMAL(20,2) COMMENT '',
  `main_ta_id` BIGINT COMMENT '',
  `create_time` TIMESTAMP COMMENT '',
  `update_time` TIMESTAMP COMMENT '',
  `tax_invoice_or_credit_note_no` STRING COMMENT '',
  `tax_invoice_or_credit_note_date` TIMESTAMP COMMENT '',
  `gst_rate` STRING COMMENT '',
  `source_system` STRING COMMENT ''

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
