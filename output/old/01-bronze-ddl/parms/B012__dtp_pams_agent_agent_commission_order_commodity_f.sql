-- ---------------------------------------------------------------------------
-- key      : B012
-- job      : dtp_pams_agent_agent_commission_order_commodity_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_order_commodity
-- source   : logical_db=agent  mysql_table=agent_commission_order_commodity
-- source(uat): rwsdb_uat_agent.agent_commission_order_commodity
-- strategy : WATERMARK_CANDIDATE
-- columns  : 16  (14 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_CANDIDATE，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_commission_order_commodity (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `order_commodity_id` STRING,
  `order_no` STRING,
  `commodity_type` STRING,
  `commodity_spec_id` STRING,
  `commodity_inst_id` STRING,
  `commodity_start_date` TIMESTAMP,
  `commodity_fee_amount` DECIMAL(13,2),
  `commodity_status` STRING,
  `commodity_status_time` TIMESTAMP,
  `attendance_number` INT,
  `order_commodity_catalog_id` STRING,
  `commission_status` STRING,
  `commission_status_time` TIMESTAMP,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_commission_order_commodity（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_CANDIDATE
