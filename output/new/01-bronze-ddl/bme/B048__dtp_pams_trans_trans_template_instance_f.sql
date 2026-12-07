-- ---------------------------------------------------------------------------
-- key      : B048
-- job      : dtp_pams_trans_trans_template_instance_f
-- layer    : bronze
-- variant  : new
-- target   : bme.bronze_raw_transaction_trans_template_instance
-- source   : logical_db=transaction  mysql_table=trans_template_instance
-- source(uat): transactiondb_new.trans_template_instance
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 12  (10 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_transaction_trans_template_instance (
  `instance_id` BIGINT COMMENT '[PK/NOT NULL]',
  `order_no` STRING COMMENT '[NOT NULL]',
  `tpl_id` INT COMMENT '[NOT NULL]',
  `node_step` INT COMMENT '[NOT NULL]',
  `exec_result` STRING,
  `exec_message` STRING,
  `trans_month` STRING,
  `create_time` TIMESTAMP COMMENT '[NOT NULL]',
  `rollback_status` STRING,
  `update_time` TIMESTAMP,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=transaction.trans_template_instance（variant=new）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): instance_id
-- 增量策略: WATERMARK_MERGE_VERIFY
