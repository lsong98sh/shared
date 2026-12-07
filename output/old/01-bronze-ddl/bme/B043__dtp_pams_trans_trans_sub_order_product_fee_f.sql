-- ---------------------------------------------------------------------------
-- key      : B043
-- job      : dtp_pams_trans_trans_sub_order_product_fee_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_sub_order_product_fee
-- source   : logical_db=transaction  mysql_table=trans_sub_order_product_fee
-- source(uat): transactiondb_new.trans_sub_order_product_fee
-- strategy : WATERMARK_INSERT_ONLY
-- columns  : 20  (18 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_INSERT_ONLY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_transaction_trans_sub_order_product_fee (
  `subs_order_prod_fee_id` BIGINT COMMENT '[PK/NOT NULL] subs_order_prod_fee_id',
  `sub_order_prod_id` BIGINT COMMENT '[NOT NULL] sub_order_prod_id',
  `order_no` STRING COMMENT 'order_no',
  `sub_order_no` STRING COMMENT 'sub_order_no',
  `offer_id` STRING COMMENT 'offer_id',
  `product_no` STRING COMMENT 'product_no',
  `fee_type` STRING COMMENT 'fee_type',
  `fee_amount` DECIMAL(8,2) COMMENT 'fee_amount',
  `fee_currency` STRING COMMENT 'fee_currency',
  `fee_discount_rate` DECIMAL(3,2) COMMENT 'fee_discount_rate',
  `fee_discount_amount` DECIMAL(8,2) COMMENT 'fee_discount_amount',
  `tax_rate` DECIMAL(5,3) COMMENT 'tax_rate',
  `tax_amount` DECIMAL(8,2) COMMENT 'tax_amount',
  `trans_month` INT COMMENT '[PK/NOT NULL] trans_month',
  `create_time` TIMESTAMP COMMENT 'create_time',
  `fee_voucher_amount` DECIMAL(8,2),
  `fee_net_amount` DECIMAL(8,2),
  `voucher_code` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=transaction.trans_sub_order_product_fee（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): subs_order_prod_fee_id, trans_month
-- 增量策略: WATERMARK_INSERT_ONLY
