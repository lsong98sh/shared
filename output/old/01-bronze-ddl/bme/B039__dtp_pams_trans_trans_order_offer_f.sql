-- ---------------------------------------------------------------------------
-- key      : B039
-- job      : dtp_pams_trans_trans_order_offer_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_order_offer
-- source   : logical_db=transaction  mysql_table=trans_order_offer
-- source(uat): transactiondb_new.trans_order_offer
-- strategy : WATERMARK_INSERT_ONLY
-- columns  : 14  (12 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_INSERT_ONLY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_transaction_trans_order_offer (
  `offer_id` BIGINT COMMENT '[PK/NOT NULL] offer_id',
  `order_no` STRING COMMENT '[NOT NULL] order_no',
  `offer_type` STRING COMMENT '[NOT NULL] offer_type',
  `offer_no` STRING COMMENT '[NOT NULL]',
  `offer_name` STRING,
  `offer_qty` INT COMMENT 'offer_qty',
  `offer_basic_price` DECIMAL(8,2) COMMENT 'offer_basic_price',
  `trans_month` INT COMMENT '[PK/NOT NULL] trans_month',
  `create_time` TIMESTAMP COMMENT 'create_time',
  `price_rule_id` BIGINT,
  `offer_mark` SMALLINT COMMENT '0-normal 1-gift',
  `offer_group` STRING COMMENT 'offer group means it is buy together',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=transaction.trans_order_offer（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): offer_id, trans_month
-- 增量策略: WATERMARK_INSERT_ONLY
