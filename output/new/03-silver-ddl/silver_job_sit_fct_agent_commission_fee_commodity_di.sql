-- ---------------------------------------------------------------------------
-- key      : S008
-- job      : pams_generate_ticket_fct_tables_1.1.1
-- layer    : silver
-- target   : parms.silver_job_sit_fct_agent_commission_fee_commodity_di
-- columns  : 18  (由该条 SQL 的输出别名解析)
-- inferred : 13/18 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_agent_commission_fee_commodity_di (
  `fee_id` STRING COMMENT '',
  `order_no` STRING COMMENT '',
  `commodity_inst_id` STRING COMMENT '',
  `commodity_spec_id` STRING COMMENT '',
  `commission_fee_amount` DECIMAL(13,2) COMMENT '',
  `commission_tax_amount` DECIMAL(13,2) COMMENT '',
  `attendance_number` INT COMMENT '',
  `status` STRING COMMENT '',
  `commission_type` STRING COMMENT '',
  `commission_status` STRING COMMENT '',
  `commission_status_time` TIMESTAMP COMMENT '',
  `commodity_status` STRING COMMENT '',
  `commodity_status_time` TIMESTAMP COMMENT '',
  `fixedgstspeedtypekey` STRING COMMENT 'TODO 类型待确认',
  `fixedspeedtypekey` STRING COMMENT 'TODO 类型待确认',
  `sap_gl_account` STRING COMMENT 'TODO 类型待确认',
  `sap_profit_center` STRING COMMENT 'TODO 类型待确认',
  `sap_cost_center` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
