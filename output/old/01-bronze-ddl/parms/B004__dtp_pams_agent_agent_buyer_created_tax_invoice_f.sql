-- ---------------------------------------------------------------------------
-- key      : B004
-- job      : dtp_pams_agent_agent_buyer_created_tax_invoice_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_buyer_created_tax_invoice
-- source   : logical_db=agent  mysql_table=agent_buyer_created_tax_invoice
-- source(uat): rwsdb_uat_agent.agent_buyer_created_tax_invoice
-- strategy : WATERMARK_MERGE
-- columns  : 26  (24 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_buyer_created_tax_invoice (
  `id` BIGINT COMMENT '[PK/NOT NULL] Increment primary key',
  `filename` STRING COMMENT 'Generated BCI file name',
  `invoice_date` DATE COMMENT '[NOT NULL] Time of invoice generation',
  `ta_id` BIGINT COMMENT '[NOT NULL] ta_profile.id',
  `ta_name` STRING COMMENT '[NOT NULL] agent_ta_company_info.company_name',
  `account_id` BIGINT COMMENT '[NOT NULL] agent_account_profile.account_id',
  `account_book_id` BIGINT COMMENT '[NOT NULL] account_book.account_book_id',
  `creator_id` BIGINT,
  `creator_name` STRING,
  `created_time` TIMESTAMP COMMENT '[NOT NULL]',
  `updater_id` BIGINT,
  `updater_name` STRING,
  `updated_time` TIMESTAMP,
  `transaction_date_from` TIMESTAMP COMMENT '[NOT NULL]',
  `transaction_date_to` TIMESTAMP COMMENT '[NOT NULL]',
  `status` STRING,
  `type` STRING,
  `relation_no` STRING,
  `agent_code` STRING,
  `invoice_fee_amount` DECIMAL(23,2),
  `gst_rate` STRING,
  `source_system` STRING,
  `commission_invoice_no` STRING,
  `fliptopup_invoice_no` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_buyer_created_tax_invoice（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE
