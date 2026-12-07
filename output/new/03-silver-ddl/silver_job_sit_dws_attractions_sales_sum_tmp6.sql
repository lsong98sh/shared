-- ---------------------------------------------------------------------------
-- key      : S006
-- job      : pams_generate_attractions_pre_tables_2.2.2
-- layer    : silver
-- target   : parms.silver_job_sit_dws_attractions_sales_sum_tmp6
-- columns  : 7  (由该条 SQL 的输出别名解析)
-- inferred : 3/7 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_attractions_sales_sum_tmp6 (
  `order_no` STRING COMMENT '',
  `plucode` STRING COMMENT 'TODO 类型待确认',
  `ticket_price` DECIMAL(20,2) COMMENT '',
  `fee_id` STRING COMMENT '',
  `sum_fee_net_amount` STRING COMMENT 'TODO 类型待确认',
  `sum_tax_amount` STRING COMMENT 'TODO 类型待确认',
  `sum_fee_net_amount_exclude_voucher` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
