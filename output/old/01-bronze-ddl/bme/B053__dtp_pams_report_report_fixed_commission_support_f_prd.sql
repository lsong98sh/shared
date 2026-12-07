-- ---------------------------------------------------------------------------
-- key      : B053
-- job      : dtp_pams_report_report_fixed_commission_support_f_prd
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_report_report_fixed_commission_support
-- source   : logical_db=report  mysql_table=report_fixed_commission_support
-- source(uat): bmereportuat.report_fixed_commission_support
-- strategy : FULL_ONLY_NO_PK
-- columns  : 72  (70 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 无主键，禁止 MERGE；只能全量覆盖（CREATE OR REPLACE）或 append
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_report_report_fixed_commission_support (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `source` STRING,
  `transaction_date` TIMESTAMP,
  `transaction_month` INT COMMENT '[PK/NOT NULL] e.g. 202004',
  `country_of_residence` STRING,
  `category_type` STRING,
  `category_name` STRING,
  `customer_group` STRING,
  `customer_group_name` STRING,
  `customer_name` STRING,
  `people_soft_customer_id` STRING,
  `pams_customer_id` STRING,
  `galaxy_customer_id` STRING,
  `gst_indicator` STRING COMMENT 'list of value(Y/N)',
  `commissionable_ta` STRING COMMENT 'list of value(Y/N)',
  `pams_booking_id` STRING,
  `galaxy_order_id` STRING,
  `attraction` STRING,
  `confirmation_commission_no` STRING,
  `bci_no` STRING,
  `pcc_no` STRING,
  `plu` STRING,
  `plu_description` STRING,
  `offer_code` STRING,
  `item_description` STRING,
  `age_group` STRING COMMENT 'Adult/Child/Senior',
  `invoice_amount_excl_gst` DECIMAL(20,2),
  `gst_amount` DECIMAL(20,2),
  `invoice_amount_incl_gst` DECIMAL(20,2),
  `ticket_validity_start_date` TIMESTAMP,
  `ticket_quantity` INT,
  `commission_amount_excl_gst` DECIMAL(20,2),
  `commission_gst_amount` DECIMAL(20,2),
  `commission_amount_inc_gst` DECIMAL(20,2),
  `commission_payment_date` TIMESTAMP,
  `commission_payment_id` STRING,
  `commission_payment_type` STRING,
  `payment_mode` STRING,
  `payment_amount` DECIMAL(20,2),
  `payment_amount_per_ticket` DECIMAL(20,2),
  `commission_rate_per_ticket_inc_gst` DECIMAL(20,2),
  `commission_type` STRING,
  `commission_speed_type_key` STRING,
  `gst_speed_type_key` STRING,
  `theme_park` STRING,
  `account_book_id` BIGINT,
  `main_ta_id` BIGINT,
  `create_time` TIMESTAMP COMMENT '[NOT NULL]',
  `update_time` TIMESTAMP COMMENT '[NOT NULL]',
  `sub_customer_name` STRING,
  `sub_customer_id` STRING,
  `offer_name` STRING,
  `total_amount_excl_gst` DECIMAL(20,2),
  `total_gst_amount` DECIMAL(20,2),
  `total_amount_incl_gst` DECIMAL(20,2),
  `order_type` STRING,
  `order_status` STRING,
  `offer_quantity` INT,
  `offer_commission_amount_excl_gst` DECIMAL(20,2),
  `offer_commission_gst_amount` DECIMAL(20,2),
  `offer_commission_amount_inc_gst` DECIMAL(20,2),
  `payment_amount_by_plu` DECIMAL(20,2),
  `offer_price` DECIMAL(20,2),
  `commission_rate_per_offer_inc_gst` DECIMAL(20,2),
  `theme_park_name` STRING,
  `invoice_no` STRING,
  `old_bci_pcc_no` STRING,
  `gst_rate` STRING COMMENT 'gst_rate',
  `relation_no` STRING COMMENT 'relation_no',
  `order_date` TIMESTAMP COMMENT 'order_date',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=report.report_fixed_commission_support（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id, transaction_month
-- 增量策略: FULL_ONLY_NO_PK
