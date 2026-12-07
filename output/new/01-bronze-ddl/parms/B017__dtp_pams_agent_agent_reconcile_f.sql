-- ---------------------------------------------------------------------------
-- key      : B017
-- job      : dtp_pams_agent_agent_reconcile_f
-- layer    : bronze
-- variant  : new
-- target   : parms.bronze_raw_agent_agent_reconcile
-- source   : logical_db=agent  mysql_table=agent_reconcile
-- source(uat): rwsdb_uat_agent.agent_reconcile
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 20  (18 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_reconcile (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `invoice_no` STRING,
  `customer_id` STRING,
  `gst_no` STRING,
  `invoice_date` TIMESTAMP,
  `theme_park` STRING,
  `commission_amt` DECIMAL(20,2),
  `commission_gst_amt` DECIMAL(20,2),
  `gst_speed_type_key` STRING,
  `comm_speed_type_key` STRING,
  `ta_name` STRING,
  `commission_type` STRING,
  `commission_payment_type` STRING,
  `create_time` TIMESTAMP,
  `update_time` TIMESTAMP,
  `sub_invoice_no` STRING,
  `gst_rate` STRING COMMENT 'gst_rate',
  `source_system` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_reconcile（variant=new）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
