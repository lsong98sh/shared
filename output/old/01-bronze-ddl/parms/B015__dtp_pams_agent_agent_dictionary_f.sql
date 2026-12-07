-- ---------------------------------------------------------------------------
-- key      : B015
-- job      : dtp_pams_agent_agent_dictionary_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_dictionary
-- source   : logical_db=agent  mysql_table=agent_dictionary
-- source(uat): rwsdb_uat_agent.agent_dictionary
-- strategy : WATERMARK_INSERT_ONLY
-- columns  : 11  (9 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_INSERT_ONLY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_dictionary (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `dict_type` STRING COMMENT '[NOT NULL]',
  `dict_type_name` STRING COMMENT '[NOT NULL]',
  `dict_sub_type` STRING,
  `dict_sub_type_name` STRING,
  `dict_id` STRING COMMENT '[NOT NULL]',
  `dict_name` STRING COMMENT '[NOT NULL]',
  `status` STRING COMMENT '[NOT NULL] 0-valid;1-invalid',
  `create_time` TIMESTAMP COMMENT '[NOT NULL]',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_dictionary（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_INSERT_ONLY
