-- ---------------------------------------------------------------------------
-- key      : S007
-- job      : pams_generate_finance_system_set
-- layer    : silver
-- target   : parms.silver_job_sit_fct_order_sap_invoice_no
-- columns  : 6  (由该条 SQL 的输出别名解析)
-- inferred : 1/6 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_order_sap_invoice_no (
  `order_no` STRING COMMENT '',
  `sap_commission_invoice_no_sale` STRING COMMENT 'TODO 类型待确认',
  `sap_commission_invoice_no_cn` STRING COMMENT 'TODO 类型待确认',
  `sap_fliptopup_invoice_no_sale` STRING COMMENT 'TODO 类型待确认',
  `sap_fliptopup_invoice_no_cn` STRING COMMENT 'TODO 类型待确认',
  `extra_no_cnt` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
