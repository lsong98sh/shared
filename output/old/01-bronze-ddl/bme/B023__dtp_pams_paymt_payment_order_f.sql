-- ---------------------------------------------------------------------------
-- key      : B023
-- job      : dtp_pams_paymt_payment_order_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_payment_payment_order
-- source   : logical_db=payment  mysql_table=payment_order
-- source(uat): paymentdb.payment_order
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 15  (13 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_payment_payment_order (
  `id` BIGINT COMMENT '[PK/NOT NULL] id',
  `external_order_no` STRING COMMENT '[NOT NULL] external order no',
  `source` STRING COMMENT '[NOT NULL]',
  `month` INT COMMENT '[PK/NOT NULL] month',
  `member_no` STRING COMMENT 'member no',
  `member_type` STRING COMMENT 'member type',
  `payment_status` INT COMMENT '[NOT NULL] -1:Payment Fail; 0:Payment Success; 1:Unpaid; 2:No show pay; 3:Refund Success; 4:Payment was cancelled; 5:Payment was timeout; 6: Refund Fail;',
  `payment_desc` STRING COMMENT 'payment description',
  `create_time` TIMESTAMP COMMENT '[NOT NULL] create time',
  `update_time` TIMESTAMP COMMENT 'update time',
  `transaction_type` STRING COMMENT 'transaction type',
  `alias_order_id` STRING COMMENT 'alias order id',
  `brand` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=payment.payment_order（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id, month
-- 增量策略: WATERMARK_MERGE_VERIFY
