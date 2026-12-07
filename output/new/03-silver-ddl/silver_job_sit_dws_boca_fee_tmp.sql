-- ---------------------------------------------------------------------------
-- key      : S008
-- job      : pams_generate_ticket_fct_tables_1.1.1
-- layer    : silver
-- target   : parms.silver_job_sit_dws_boca_fee_tmp
-- columns  : 47  (由该条 SQL 的输出别名解析)
-- inferred : 37/47 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_boca_fee_tmp (
  `order_no` STRING COMMENT '',
  `offer_id` BIGINT COMMENT '',
  `offer_no` STRING COMMENT '',
  `delivery_mode` STRING COMMENT '',
  `reference_no` STRING COMMENT '',
  `country` STRING COMMENT '',
  `coba_plu` STRING COMMENT '',
  `delivery_unit_amount` DECIMAL(8,2) COMMENT '',
  `delivery_count` INT COMMENT '',
  `delivery_total_amount` DECIMAL(8,2) COMMENT '',
  `order_source_channel` STRING COMMENT 'TODO 类型待确认',
  `partnersinvoiceno` STRING COMMENT 'TODO 类型待确认',
  `trans_time` TIMESTAMP COMMENT '',
  `trans_channel` STRING COMMENT '',
  `offer_name` STRING COMMENT '',
  `category` STRING COMMENT '',
  `dict_name_category_name` STRING COMMENT 'TODO 类型待确认',
  `customer_group` STRING COMMENT '',
  `dict_name_customer_group_name` STRING COMMENT 'TODO 类型待确认',
  `company_name` STRING COMMENT '',
  `account_book_type` STRING COMMENT '',
  `agent_ta_mapping_ta_id` STRING COMMENT 'TODO 类型待确认',
  `galaxy_customer_id` STRING COMMENT '',
  `ta_id` BIGINT COMMENT '',
  `ta_name` STRING COMMENT '',
  `comments` STRING COMMENT '',
  `rwsreferenceno` STRING COMMENT 'TODO 类型待确认',
  `trans_order_customer_ta_id` STRING COMMENT 'TODO 类型待确认',
  `gst_indicator` STRING COMMENT '',
  `commissionable_ta` STRING COMMENT '',
  `trans_type` STRING COMMENT '',
  `trans_status` STRING COMMENT '',
  `fee_id` STRING COMMENT '',
  `payment_mode` STRING COMMENT '',
  `payment_time` TIMESTAMP COMMENT '',
  `account_book_id` BIGINT COMMENT '',
  `peoplesoft_ar_account_id` STRING COMMENT '',
  `peoplesoft_ewallet_id` STRING COMMENT '',
  `sales_person` STRING COMMENT '',
  `market` STRING COMMENT '',
  `dict_name_ta_market_name` STRING COMMENT 'TODO 类型待确认',
  `card_type` STRING COMMENT '',
  `payment_reference_id` STRING COMMENT '',
  `main_ta_id` BIGINT COMMENT '',
  `fixed_com_flag` STRING COMMENT 'TODO 类型待确认',
  `commission_flag` STRING COMMENT 'TODO 类型待确认',
  `plu_desc` STRING COMMENT ''

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
