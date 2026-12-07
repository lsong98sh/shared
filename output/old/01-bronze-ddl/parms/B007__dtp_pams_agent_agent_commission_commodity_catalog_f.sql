-- ---------------------------------------------------------------------------
-- key      : B007
-- job      : dtp_pams_agent_agent_commission_commodity_catalog_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_commodity_catalog
-- source   : logical_db=agent  mysql_table=agent_commission_commodity_catalog
-- source(uat): rwsdb_uat_agent.agent_commission_commodity_catalog
-- strategy : WATERMARK_INSERT_ONLY
-- columns  : 14  (12 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_INSERT_ONLY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_commission_commodity_catalog (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `commodity_type` STRING,
  `commodity_spec_id` STRING,
  `parent_commodity_spec_type` STRING,
  `parent_commodity_spec_id` STRING,
  `create_time` TIMESTAMP,
  `theme_park_code` STRING,
  `commodity_description` STRING,
  `commodity_catalog_id` STRING,
  `commodity_path` STRING,
  `root_commodity_spec_type` STRING,
  `root_commodity_spec_id` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_commission_commodity_catalog（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_INSERT_ONLY
