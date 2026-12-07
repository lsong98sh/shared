-- ---------------------------------------------------------------------------
-- key      : B021
-- job      : dtp_pams_paymt_payment_gateway_config_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_payment_payment_gateway_config
-- source   : logical_db=payment  mysql_table=payment_gateway_config
-- source(uat): paymentdb.payment_gateway_config
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 14  (12 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_payment_payment_gateway_config (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `card_type` STRING COMMENT '[NOT NULL] Card types, such as VISA, MASTERCARD, etc',
  `merchant_id` STRING COMMENT '[NOT NULL] merchant id',
  `payment_gateway` STRING COMMENT '[NOT NULL] Payment gateway types, such as MPGS, Alipay, WireCard',
  `status` INT COMMENT '[NOT NULL] 0-valid;1-invalid',
  `create_time` TIMESTAMP COMMENT '[NOT NULL] created time',
  `update_time` TIMESTAMP COMMENT 'update ime',
  `source` STRING COMMENT '[NOT NULL] source',
  `enable_3ds` STRING COMMENT '[NOT NULL] Y-Yes N-No',
  `action` STRING COMMENT '[NOT NULL] action',
  `suppress_tickets` STRING COMMENT 'Y-Yes N-No',
  `remark` STRING COMMENT 'remark',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=payment.payment_gateway_config（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
