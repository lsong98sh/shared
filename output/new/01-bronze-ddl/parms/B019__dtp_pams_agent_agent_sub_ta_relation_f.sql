-- ---------------------------------------------------------------------------
-- key      : B019
-- job      : dtp_pams_agent_agent_sub_ta_relation_f
-- layer    : bronze
-- variant  : new
-- target   : parms.bronze_raw_agent_agent_sub_ta_relation
-- source   : logical_db=agent  mysql_table=agent_sub_ta_relation
-- source(uat): rwsdb_uat_agent.agent_sub_ta_relation
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 9  (7 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_sub_ta_relation (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `ta_id` BIGINT COMMENT '[NOT NULL] TA Id',
  `sub_ta_id` BIGINT COMMENT '[NOT NULL] sub TA Id',
  `status` STRING COMMENT '00: Approved or Effective 01: pending approval 02: rejected 99: ineffective',
  `create_time` TIMESTAMP COMMENT '[NOT NULL]',
  `update_time` TIMESTAMP,
  `enable` STRING COMMENT 'active status',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_sub_ta_relation（variant=new）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
