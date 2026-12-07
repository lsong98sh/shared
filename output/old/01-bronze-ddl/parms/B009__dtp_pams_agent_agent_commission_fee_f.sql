-- ---------------------------------------------------------------------------
-- key      : B009
-- job      : dtp_pams_agent_agent_commission_fee_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_fee
-- source   : logical_db=agent  mysql_table=agent_commission_fee
-- source(uat): rwsdb_uat_agent.agent_commission_fee
-- strategy : WATERMARK_CANDIDATE
-- columns  : 24  (22 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_CANDIDATE，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_commission_fee (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `fee_id` STRING,
  `agent_id` STRING,
  `order_no` STRING,
  `commission_type` STRING,
  `commission_fee_amount` DECIMAL(13,2),
  `commission_tax_amount` DECIMAL(13,2),
  `commission_status` STRING,
  `commission_status_time` TIMESTAMP,
  `description` STRING,
  `create_time` TIMESTAMP,
  `tpl_id` STRING,
  `fee_start_date` TIMESTAMP,
  `fee_end_date` TIMESTAMP,
  `status` STRING,
  `status_time` TIMESTAMP,
  `report_file` STRING,
  `report_file_path` STRING,
  `calculation_cycle` STRING,
  `commission_gst_amount` DECIMAL(13,2) COMMENT 'commission gst amount',
  `file_status` STRING,
  `file_source_name` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_commission_fee（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_CANDIDATE
