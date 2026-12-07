-- ---------------------------------------------------------------------------
-- key      : B041
-- job      : dtp_pams_trans_trans_order_spec_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_order_spec
-- source   : logical_db=transaction  mysql_table=trans_order_spec
-- source(uat): transactiondb_new.trans_order_spec
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 10  (8 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_transaction_trans_order_spec (
  `id` BIGINT COMMENT '[PK/NOT NULL] id',
  `order_no` STRING COMMENT 'order_no',
  `sub_order_no` STRING COMMENT 'sub_order_no',
  `spec_name` STRING COMMENT 'spec_name',
  `spec_value` STRING,
  `trans_month` INT COMMENT '[PK/NOT NULL] trans_month',
  `create_time` TIMESTAMP COMMENT 'create_time',
  `update_time` TIMESTAMP COMMENT 'update_time',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=transaction.trans_order_spec（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id, trans_month
-- 增量策略: WATERMARK_MERGE_VERIFY
