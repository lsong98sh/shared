-- ---------------------------------------------------------------------------
-- key      : S015
-- job      : pams_generate_ticket_fct_tables_1.1.1
-- layer    : silver
-- target   : parms.silver_job_sit_fct_trans_sub_order_product_tmp
-- columns  : 63  (由该条 SQL 的输出别名解析)
-- inferred : 44/63 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_trans_sub_order_product_tmp (
  `sub_order_prod_id` BIGINT COMMENT '',
  `offer_id` BIGINT COMMENT '',
  `order_no` STRING COMMENT '',
  `offer_no` STRING COMMENT '',
  `product_basic_price` DECIMAL(8,2) COMMENT '',
  `origin_price` DECIMAL(8,2) COMMENT '',
  `inure_time` TIMESTAMP COMMENT '',
  `product_type` STRING COMMENT '',
  `product_qty` INT COMMENT '',
  `tax_rate` DECIMAL(5,3) COMMENT '',
  `fee_net_amount` DECIMAL(8,2) COMMENT '',
  `tax_amount` DECIMAL(8,2) COMMENT '',
  `trans_type` STRING COMMENT '',
  `trans_channel` STRING COMMENT '',
  `trans_status` STRING COMMENT '',
  `trans_time` TIMESTAMP COMMENT '',
  `trans_fee` DECIMAL(8,2) COMMENT '',
  `trans_net_fee` DECIMAL(8,2) COMMENT '',
  `payment_mode` STRING COMMENT '',
  `payment_time` TIMESTAMP COMMENT '',
  `create_by` STRING COMMENT '',
  `approve_by` STRING COMMENT '',
  `relation_order_no` STRING COMMENT '',
  `external_order_no` STRING COMMENT '',
  `comments` STRING COMMENT '',
  `trans_order_customer_ta_id` STRING COMMENT 'TODO 类型待确认',
  `ta_name` STRING COMMENT '',
  `main_ta_id` BIGINT COMMENT '',
  `main_ta_name` STRING COMMENT '',
  `country_code` STRING COMMENT '',
  `offer_name` STRING COMMENT '',
  `offer_qty` INT COMMENT '',
  `offer_basic_price` DECIMAL(8,2) COMMENT '',
  `peoplesoft_ar_account_id` STRING COMMENT '',
  `peoplesoft_ewallet_id` STRING COMMENT '',
  `agent_ta_mapping_ta_id` STRING COMMENT 'TODO 类型待确认',
  `ta_id` BIGINT COMMENT '',
  `market` STRING COMMENT '',
  `sales_person` STRING COMMENT '',
  `company_name` STRING COMMENT '',
  `customer_group` STRING COMMENT '',
  `category` STRING COMMENT '',
  `galaxy_customer_id` STRING COMMENT '',
  `gst_reg_no` STRING COMMENT '',
  `plucode` STRING COMMENT 'TODO 类型待确认',
  `rwsreferenceno` STRING COMMENT 'TODO 类型待确认',
  `pludescription` STRING COMMENT 'TODO 类型待确认',
  `park` STRING COMMENT 'TODO 类型待确认',
  `sessiontime` STRING COMMENT 'TODO 类型待确认',
  `agegroup` STRING COMMENT 'TODO 类型待确认',
  `visualid` STRING COMMENT 'TODO 类型待确认',
  `visitdate` STRING COMMENT 'TODO 类型待确认',
  `admission` STRING COMMENT '',
  `tickettype` STRING COMMENT 'TODO 类型待确认',
  `packagespec` STRING COMMENT 'TODO 类型待确认',
  `parkname` STRING COMMENT 'TODO 类型待确认',
  `numofpax` STRING COMMENT 'TODO 类型待确认',
  `numofpaxreal` STRING COMMENT 'TODO 类型待确认',
  `quantity` INT COMMENT '',
  `vidrefundgroup` STRING COMMENT 'TODO 类型待确认',
  `benefit_voucher_amount` STRING COMMENT 'TODO 类型待确认',
  `benefit_voucher_tax` STRING COMMENT 'TODO 类型待确认',
  _col_unknown STRING COMMENT 'TODO 表达式无别名'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
