-- ---------------------------------------------------------------------------
-- key      : B002
-- job      : dtp_pams_agent_account_book_flow_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_account_book_flow
-- source   : logical_db=agent  mysql_table=account_book_flow
-- source(uat): rwsdb_uat_agent.account_book_flow
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 35  (33 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_account_book_flow (
  `account_book_flow_id` BIGINT COMMENT '[PK/NOT NULL] ID',
  `account_book_id` BIGINT COMMENT '[NOT NULL] ACCOUNT BOOK ID',
  `account_book_type` STRING COMMENT '[NOT NULL] ACCOUNT BOOK TYPE',
  `account_id` BIGINT COMMENT '[NOT NULL] ACCOUNT ID',
  `transaction_id` STRING COMMENT 'TRANSACTION ID',
  `tran_type` STRING COMMENT 'TRANSACTION ID',
  `reference_no` STRING COMMENT 'REFERENCE NO',
  `galaxy_order_no` STRING,
  `ta_reference_no` STRING,
  `pre_balance` DECIMAL(23,2),
  `cur_balance` DECIMAL(23,2),
  `charge` DECIMAL(23,2),
  `flow` INT COMMENT '0 in,1 out',
  `gst_amount` DECIMAL(23,2),
  `bef_gst_amount` DECIMAL(23,2),
  `tax_ratio` DECIMAL(5,4),
  `invoice_no` STRING COMMENT 'INVOICE_NO',
  `source_transaction_id` STRING COMMENT 'SOURCE TRANSACTION ID',
  `source_transaction_time` TIMESTAMP COMMENT 'SOURCE TRANSACTION TIME',
  `source_transaction_desc` STRING,
  `source_system` STRING COMMENT 'SOURCE SYSTEM',
  `remark` STRING COMMENT 'REMARK',
  `status` STRING COMMENT 'STATUS',
  `status_time` TIMESTAMP,
  `create_time` TIMESTAMP,
  `update_time` TIMESTAMP,
  `creator` STRING COMMENT 'CREATOR',
  `updater` STRING COMMENT 'UPDATER',
  `source_invoice_no` STRING COMMENT 'SOURCE INVOICE_NO',
  `source_account_book_id` STRING,
  `hana_customer_no` STRING,
  `sap_source_account_book_id` STRING,
  `finance_system` STRING COMMENT 'PSFT / SAP: finance system the flow belongs to',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.account_book_flow（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): account_book_flow_id
-- 增量策略: WATERMARK_MERGE_VERIFY
