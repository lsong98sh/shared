-- ---------------------------------------------------------------------------
-- key      : B042
-- job      : dtp_pams_trans_trans_sub_order_product_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_sub_order_product
-- source   : logical_db=transaction  mysql_table=trans_sub_order_product
-- source(uat): transactiondb_new.trans_sub_order_product
-- strategy : WATERMARK_CANDIDATE
-- columns  : 24  (22 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_CANDIDATE，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_transaction_trans_sub_order_product (
  `sub_order_prod_id` BIGINT COMMENT '[PK/NOT NULL] sub_order_prod_id',
  `parent_sub_order_prod_id` BIGINT COMMENT 'parent_sub_order_prod_id',
  `offer_id` BIGINT COMMENT 'offer_id',
  `order_no` STRING COMMENT 'order_no',
  `sub_order_no` STRING COMMENT 'sub_order_no',
  `offer_type` STRING COMMENT 'offer_type',
  `offer_no` STRING COMMENT 'offer_no',
  `product_no` STRING COMMENT '[NOT NULL]',
  `product_type` STRING COMMENT 'product_type',
  `product_name` STRING COMMENT 'product_name',
  `product_qty` INT COMMENT 'product_qty',
  `product_chanel` STRING COMMENT 'product_chanel',
  `product_basic_price` DECIMAL(8,2) COMMENT 'product_basic_price',
  `origin_price` DECIMAL(8,2) COMMENT 'product_origin_price',
  `trans_month` INT COMMENT '[PK/NOT NULL]',
  `inure_time` TIMESTAMP,
  `comment` STRING,
  `expire_time` TIMESTAMP,
  `create_time` TIMESTAMP COMMENT 'create_time',
  `product_mark` SMALLINT COMMENT '0-normal 1-gift',
  `discount_amount` DECIMAL(10,2),
  `point_amount` DECIMAL(10,2),
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=transaction.trans_sub_order_product（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): sub_order_prod_id, trans_month
-- 增量策略: WATERMARK_CANDIDATE
