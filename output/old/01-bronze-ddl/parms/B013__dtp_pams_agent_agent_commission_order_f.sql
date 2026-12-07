-- ---------------------------------------------------------------------------
-- key      : B013
-- job      : dtp_pams_agent_agent_commission_order_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_order
-- source   : logical_db=agent  mysql_table=agent_commission_order
-- source(uat): rwsdb_uat_agent.agent_commission_order
-- strategy : WATERMARK_CANDIDATE
-- columns  : 14  (12 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_CANDIDATE，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_commission_order (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `order_no` STRING,
  `order_payment_type` STRING,
  `usage_scope` STRING,
  `order_time` TIMESTAMP,
  `order_status` STRING,
  `order_status_time` TIMESTAMP,
  `commission_status` STRING,
  `commission_status_time` TIMESTAMP,
  `create_time` TIMESTAMP,
  `agent_id` STRING,
  `transaction_no` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_commission_order（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_CANDIDATE
