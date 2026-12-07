-- ---------------------------------------------------------------------------
-- key      : B022
-- job      : dtp_pams_paymt_payment_mpgs_trans_record_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_payment_payment_mpgs_trans_record
-- source   : logical_db=payment  mysql_table=payment_mpgs_trans_record
-- source(uat): paymentdb.payment_mpgs_trans_record
-- strategy : WATERMARK_INSERT_ONLY
-- columns  : 14  (12 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_INSERT_ONLY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_payment_payment_mpgs_trans_record (
  `id` BIGINT COMMENT '[PK/NOT NULL] id',
  `payment_order_id` INT COMMENT '[NOT NULL] payment order id',
  `payment_sub_order_id` BIGINT COMMENT '[NOT NULL] payment order id',
  `mpgs_order_id` STRING COMMENT '[NOT NULL] mpgs order id',
  `transaction_id` STRING COMMENT 'transaction id',
  `transaction_type` STRING COMMENT 'transaction type',
  `payment_gateway_id` STRING COMMENT 'payment gateway id',
  `month` INT COMMENT '[PK/NOT NULL] month',
  `create_time` TIMESTAMP COMMENT '[NOT NULL] create time',
  `result` STRING COMMENT 'result',
  `amount` DECIMAL(18,2) COMMENT 'amount',
  `currency` STRING COMMENT 'currency',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=payment.payment_mpgs_trans_record（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id, month
-- 增量策略: WATERMARK_INSERT_ONLY
