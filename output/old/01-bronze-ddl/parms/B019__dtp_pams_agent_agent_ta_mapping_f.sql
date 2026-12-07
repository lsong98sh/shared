-- ---------------------------------------------------------------------------
-- key      : B019
-- job      : dtp_pams_agent_agent_ta_mapping_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_ta_mapping
-- source   : logical_db=agent  mysql_table=agent_ta_mapping
-- source(uat): rwsdb_uat_agent.agent_ta_mapping
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 34  (32 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_ta_mapping (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `ta_id` BIGINT COMMENT '[NOT NULL] TA Id',
  `account_id` BIGINT,
  `opera_ewallet` STRING,
  `opera_ar_credit` STRING,
  `galaxy_ewallet` STRING,
  `galaxy_ar_credit` STRING,
  `snapp_ewallet` STRING,
  `snapp_ar_credit` STRING,
  `peoplesoft_ewallet_id` STRING,
  `hana_customer_no` STRING,
  `peoplesoft_ar_account_id` STRING,
  `ar_account_commencement_date` DATE,
  `ar_account_end_date` DATE,
  `ar_fixed_threshold` STRING,
  `security_deposit_amount` STRING,
  `ewallet_fixed_threshold` STRING,
  `guarantee_amount` STRING,
  `guarantee_expiry_date` DATE,
  `currency` STRING,
  `credit_term` STRING,
  `credit_limit` STRING,
  `sales_model` STRING COMMENT '01: commission 02: discount',
  `product` STRING COMMENT '01: hotel 02: attractions',
  `create_time` TIMESTAMP COMMENT '[NOT NULL]',
  `update_time` TIMESTAMP,
  `status` STRING COMMENT '[NOT NULL]',
  `control_flag` STRING COMMENT 'ones place:1=modified product Tens:1=SS Modified hundreds digit: 1=AR Modified thousands digit: reserve',
  `ewallet_type` STRING,
  `ar_credit_type` STRING,
  `sap_ewallet_id` STRING,
  `sap_ar_account_id` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_ta_mapping（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
