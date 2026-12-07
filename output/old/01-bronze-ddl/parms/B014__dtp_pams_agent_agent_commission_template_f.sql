-- ---------------------------------------------------------------------------
-- key      : B014
-- job      : dtp_pams_agent_agent_commission_template_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_template
-- source   : logical_db=agent  mysql_table=agent_commission_template
-- source(uat): rwsdb_uat_agent.agent_commission_template
-- strategy : WATERMARK_CANDIDATE
-- columns  : 19  (17 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_CANDIDATE，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_commission_template (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `tpl_id` STRING,
  `commission_name` STRING,
  `commission_type` STRING,
  `commission_scheme` STRING,
  `commission_value` DECIMAL(15,4),
  `usage_scope` STRING,
  `status` STRING,
  `status_time` TIMESTAMP,
  `create_staff` STRING,
  `create_time` TIMESTAMP,
  `effective_date` DATE,
  `expiry_date` DATE,
  `caluculate_cycle` STRING,
  `use_status` STRING,
  `modify_staff` STRING,
  `tpl_version` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_commission_template（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_CANDIDATE
