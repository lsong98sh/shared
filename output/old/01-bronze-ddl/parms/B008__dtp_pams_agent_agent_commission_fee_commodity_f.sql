-- ---------------------------------------------------------------------------
-- key      : B008
-- job      : dtp_pams_agent_agent_commission_fee_commodity_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_fee_commodity
-- source   : logical_db=agent  mysql_table=agent_commission_fee_commodity
-- source(uat): rwsdb_uat_agent.agent_commission_fee_commodity
-- strategy : FULL_ONLY_NO_TS
-- columns  : 16  (14 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 FULL_ONLY_NO_TS，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_commission_fee_commodity (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `fee_id` STRING,
  `tpl_id` STRING,
  `commission_type` STRING,
  `commission_fee_amount` DECIMAL(13,2),
  `commission_tax_amount` DECIMAL(13,2),
  `order_no` STRING,
  `commodity_type` STRING,
  `commodity_spec_id` STRING,
  `commodity_inst_id` STRING,
  `commodity_fee_amount` DECIMAL(13,2),
  `attendance_number` INT,
  `commodity_catalog_id` STRING,
  `commission_gst_amount` DECIMAL(13,2) COMMENT 'commission gst amount',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_commission_fee_commodity（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: FULL_ONLY_NO_TS
