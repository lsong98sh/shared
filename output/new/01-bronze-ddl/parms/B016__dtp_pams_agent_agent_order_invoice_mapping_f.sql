-- ---------------------------------------------------------------------------
-- key      : B016
-- job      : dtp_pams_agent_agent_order_invoice_mapping_f
-- layer    : bronze
-- variant  : new
-- target   : parms.bronze_raw_agent_agent_order_invoice_mapping
-- source   : logical_db=agent  mysql_table=agent_order_invoice_mapping
-- source(uat): rwsdb_uat_agent.agent_order_invoice_mapping
-- strategy : WATERMARK_MERGE
-- columns  : 8  (6 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_order_invoice_mapping (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `order_no` STRING COMMENT '[NOT NULL]',
  `invoice_type` STRING COMMENT '[NOT NULL] COMMISSION/FLIP_TOPUP',
  `invoice_no` STRING COMMENT '[NOT NULL]',
  `create_time` TIMESTAMP,
  `update_time` TIMESTAMP,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_order_invoice_mapping（variant=new）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE
