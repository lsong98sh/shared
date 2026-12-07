-- ---------------------------------------------------------------------------
-- key      : B024
-- job      : dtp_pams_paymt_payment_sub_order_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_payment_payment_sub_order
-- source   : logical_db=payment  mysql_table=payment_sub_order
-- source(uat): paymentdb.payment_sub_order
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 22  (20 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_payment_payment_sub_order (
  `id` BIGINT COMMENT '[PK/NOT NULL] id',
  `payment_order_id` BIGINT COMMENT '[NOT NULL] payment order id',
  `external_sub_order_no` STRING COMMENT 'external sub order no',
  `month` INT COMMENT '[PK/NOT NULL] month',
  `payment_type` STRING COMMENT '[NOT NULL] payment type: PAY/REFUND',
  `payment_sub_type` STRING COMMENT 'payment sub type : prepaid、postpaid',
  `payment_gateway_id` STRING COMMENT 'payment gateway id',
  `payment_amount` DECIMAL(18,2) COMMENT '[NOT NULL] amount',
  `payment_currency` STRING COMMENT '[NOT NULL] currency',
  `payment_time` TIMESTAMP COMMENT 'payment time',
  `payment_status` INT COMMENT '[NOT NULL] -1:Payment Fail; 0:Payment Success; 1:Unpaid; 2:No show pay; 3:Refund Success; 4:Payment was cancelled; 5:Payment was timeout; 6: Refund Fail;',
  `channel_txn_id` STRING COMMENT 'channel txn id',
  `channel_txn_time` TIMESTAMP COMMENT 'channel txn time	',
  `error_code` STRING COMMENT 'error code',
  `error_msg` STRING COMMENT 'error msg',
  `create_time` TIMESTAMP COMMENT '[NOT NULL] create time',
  `update_time` TIMESTAMP COMMENT 'update time',
  `payment_channel` STRING COMMENT 'payment channel',
  `order_type` STRING COMMENT 'order type',
  `order_name` STRING COMMENT 'order name',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=payment.payment_sub_order（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id, month
-- 增量策略: WATERMARK_MERGE_VERIFY
