-- ---------------------------------------------------------------------------
-- key      : B027
-- job      : dtp_pams_prod_prod_content_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_product_prod_content
-- source   : logical_db=product  mysql_table=prod_content
-- source(uat): productdb_new.prod_content
-- strategy : WATERMARK_MERGE
-- columns  : 11  (9 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_product_prod_content (
  `id` INT COMMENT '[PK/NOT NULL]',
  `resource_type` STRING COMMENT '[NOT NULL]',
  `resource_no` STRING COMMENT '[NOT NULL]',
  `content_type` STRING COMMENT '[NOT NULL]',
  `content_language` STRING COMMENT '[NOT NULL]',
  `content_value` STRING COMMENT '[NOT NULL] CONTENT_VALUE',
  `content_description` STRING,
  `create_time` TIMESTAMP,
  `update_time` TIMESTAMP,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=product.prod_content（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE
