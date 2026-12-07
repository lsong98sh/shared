-- ---------------------------------------------------------------------------
-- key      : B022
-- job      : dtp_pams_paymt_pay_trans_order_detail_f
-- layer    : bronze
-- variant  : new
-- target   : bme.bronze_raw_payment_pay_trans_order_detail
-- source   : logical_db=payment  mysql_table=pay_trans_order_detail
-- source(uat): paymentdb.pay_trans_order_detail
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 15  (13 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_payment_pay_trans_order_detail (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `payment_no` STRING COMMENT '[NOT NULL]',
  `order_no` STRING COMMENT '[NOT NULL]',
  `trans_month` INT COMMENT '[PK/NOT NULL]',
  `payment_amount` DECIMAL(13,2) COMMENT '[NOT NULL]',
  `payment_currency` STRING COMMENT '[NOT NULL]',
  `payment_channel` STRING COMMENT '[NOT NULL]',
  `payment_time` TIMESTAMP,
  `channel_txn_id` STRING,
  `channel_txn_time` TIMESTAMP,
  `channel_status` STRING,
  `create_time` TIMESTAMP COMMENT '[NOT NULL]',
  `update_time` TIMESTAMP,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=payment.pay_trans_order_detail（variant=new）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id, trans_month
-- 增量策略: WATERMARK_MERGE_VERIFY
