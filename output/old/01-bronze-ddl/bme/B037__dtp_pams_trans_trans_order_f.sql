-- ---------------------------------------------------------------------------
-- key      : B037
-- job      : dtp_pams_trans_trans_order_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_order
-- source   : logical_db=transaction  mysql_table=trans_order
-- source(uat): transactiondb_new.trans_order
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 39  (37 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_transaction_trans_order (
  `order_no` STRING COMMENT '[PK/NOT NULL] order_no',
  `trans_type` STRING,
  `trans_tpl_id` INT COMMENT 'trans_tpl_id',
  `trans_channel` STRING COMMENT 'trans_channel',
  `trans_status` STRING COMMENT 'trans_status',
  `status_desc` STRING COMMENT 'status_desc',
  `trans_time` TIMESTAMP COMMENT 'trans_time',
  `trans_fee` DECIMAL(8,2) COMMENT 'trans_fee',
  `revise_time` TIMESTAMP COMMENT 'revise_time',
  `cancel_time` TIMESTAMP COMMENT 'cancel_time',
  `payment_no` STRING COMMENT 'payment_no',
  `payment_time` TIMESTAMP COMMENT 'payment_time',
  `trans_month` INT COMMENT '[PK/NOT NULL] trans_month',
  `create_time` TIMESTAMP COMMENT 'create_time',
  `comments` STRING COMMENT 'comments',
  `trans_voucher_fee` DECIMAL(8,2),
  `trans_net_fee` DECIMAL(8,2),
  `trans_voucher_code` STRING,
  `voucher_denomination` DECIMAL(8,2),
  `order_language` STRING,
  `sub_trans_status` STRING,
  `payment_mode` STRING,
  `relation_order_no` STRING,
  `update_time` TIMESTAMP,
  `relation` STRING,
  `activity_id` STRING,
  `cancel_code` STRING,
  `modify_time` TIMESTAMP,
  `create_by` STRING,
  `update_by` STRING,
  `external_order_no` STRING,
  `payment_link` STRING,
  `payment_card_type` STRING,
  `approve_by` STRING,
  `promo_code` STRING,
  `discount_amount` DECIMAL(10,2),
  `is_gaming` BYTE,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=transaction.trans_order（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): order_no, trans_month
-- 增量策略: WATERMARK_MERGE_VERIFY
