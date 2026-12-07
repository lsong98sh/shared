-- ---------------------------------------------------------------------------
-- key      : B003
-- job      : dtp_pams_agent_account_withdrawal_admin_fee
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_account_withdrawal_admin_fee
-- source   : logical_db=agent  mysql_table=account_withdrawal_admin_fee
-- source(uat): rwsdb_uat_agent.account_withdrawal_admin_fee
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 14  (12 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_account_withdrawal_admin_fee (
  `id` INT COMMENT '[PK/NOT NULL]',
  `account_book_flow_id` BIGINT COMMENT '[NOT NULL] account book flow id',
  `account_book_id` BIGINT COMMENT '[NOT NULL] account book id',
  `invoice_no` STRING COMMENT 'invoice no',
  `percent_value` DECIMAL(4,2) COMMENT 'percent value',
  `pay_method` STRING COMMENT 'pay method',
  `amount` DECIMAL(23,2) COMMENT 'amount',
  `bef_gst_amount` DECIMAL(23,2) COMMENT 'bfe gst amount',
  `gst_amount` DECIMAL(23,2) COMMENT 'gst amount',
  `accounting_date` TIMESTAMP COMMENT 'accounting date',
  `create_time` TIMESTAMP COMMENT 'create time',
  `update_time` TIMESTAMP COMMENT 'update time',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.account_withdrawal_admin_fee（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
