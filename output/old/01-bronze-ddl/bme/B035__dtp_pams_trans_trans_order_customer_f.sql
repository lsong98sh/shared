-- ---------------------------------------------------------------------------
-- key      : B035
-- job      : dtp_pams_trans_trans_order_customer_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_order_customer
-- source   : logical_db=transaction  mysql_table=trans_order_customer
-- source(uat): transactiondb_new.trans_order_customer
-- strategy : WATERMARK_INSERT_ONLY
-- columns  : 38  (36 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_INSERT_ONLY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_transaction_trans_order_customer (
  `order_cust_id` BIGINT COMMENT '[PK/NOT NULL] order_cust_id',
  `order_no` STRING COMMENT '[NOT NULL] order_no',
  `sub_order_product_id` BIGINT,
  `customer_order` INT COMMENT 'When the customer is a hotel guest, here is the order of the customer, ranking first is the main registrant',
  `customer_type` STRING COMMENT 'customer_type',
  `customer_id` STRING COMMENT 'customer_id',
  `first_name` STRING COMMENT 'first_name',
  `last_name` STRING COMMENT 'last_name',
  `phone_no` STRING,
  `email` STRING COMMENT 'email',
  `address` STRING COMMENT 'address',
  `birth` STRING,
  `gender` STRING,
  `nationality` STRING,
  `state` STRING,
  `city` STRING,
  `zip` STRING,
  `identification_no` STRING,
  `identification_type` STRING,
  `trans_month` INT COMMENT '[PK/NOT NULL] trans_month',
  `create_time` TIMESTAMP COMMENT '[NOT NULL] create_time',
  `member_no` STRING,
  `member_type` STRING,
  `is_encryption` BIGINT,
  `country_code` STRING,
  `ta_id` BIGINT,
  `ta_name` STRING,
  `company_name` STRING,
  `account_id` STRING,
  `main_ta_id` BIGINT,
  `wheel_chair` STRING,
  `main_ta_name` STRING,
  `ng_id` STRING,
  `additional_ng_id` STRING,
  `additional_ng_id_type` STRING,
  `membership_level` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=transaction.trans_order_customer（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): order_cust_id, trans_month
-- 增量策略: WATERMARK_INSERT_ONLY
