-- ---------------------------------------------------------------------------
-- key      : B001
-- job      : dtp_pams_agent_account_book_f
-- layer    : bronze
-- variant  : new
-- target   : parms.bronze_raw_agent_account_book
-- source   : logical_db=agent  mysql_table=account_book
-- source(uat): rwsdb_uat_agent.account_book
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 21  (19 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_account_book (
  `account_book_id` BIGINT COMMENT '[PK/NOT NULL] ID',
  `account_id` BIGINT COMMENT '[NOT NULL] ACCOUNT_ID',
  `account_book_type` STRING COMMENT '[NOT NULL] ACCOUNT BOOK TYPE',
  `expire_date` TIMESTAMP,
  `source_account_book_id` STRING COMMENT 'SOURCE ACCOUNT_BOOK_ID: eWallet or ar',
  `hana_customer_no` STRING,
  `source_system` STRING COMMENT 'SOURCE SYSTEM',
  `balance` DECIMAL(23,2),
  `status` STRING COMMENT 'STATUS',
  `status_time` TIMESTAMP,
  `create_time` TIMESTAMP,
  `update_time` TIMESTAMP,
  `creator` STRING COMMENT 'CREATOR',
  `updater` STRING COMMENT 'UPDATER',
  `remark` STRING,
  `sap_source_account_book_id` STRING,
  `pending_withdrawal` DECIMAL(23,2),
  `ar_credit_initialized` BYTE COMMENT '[NOT NULL]',
  `sap_ar_credit_replay_start` BIGINT COMMENT '[NOT NULL]',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.account_book（variant=new）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): account_book_id
-- 增量策略: WATERMARK_MERGE_VERIFY
