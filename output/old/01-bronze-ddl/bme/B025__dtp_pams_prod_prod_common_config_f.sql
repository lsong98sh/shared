-- ---------------------------------------------------------------------------
-- key      : B025
-- job      : dtp_pams_prod_prod_common_config_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_product_prod_common_config
-- source   : logical_db=product  mysql_table=prod_common_config
-- source(uat): productdb_new.prod_common_config
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 21  (19 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_product_prod_common_config (
  `id` INT COMMENT '[PK/NOT NULL] ID',
  `type` STRING COMMENT 'type',
  `type_name` STRING COMMENT 'type_name',
  `sub_type` STRING COMMENT 'sub_type',
  `sub_type_name` STRING COMMENT 'sub_type_name',
  `func` STRING COMMENT 'function',
  `func_name` STRING COMMENT 'function_name',
  `sub_func` STRING COMMENT 'sub_function',
  `sub_fun_name` STRING COMMENT 'sub_function_name',
  `item` STRING COMMENT 'configuration_item',
  `item_name` STRING COMMENT 'configuration_item',
  `item_value` STRING COMMENT 'configuration_item_value',
  `remarks` STRING COMMENT 'remarks',
  `stuff_id` STRING COMMENT 'Creator_ID',
  `start_time` TIMESTAMP COMMENT 'effective time',
  `end_time` TIMESTAMP COMMENT 'expiry time',
  `status` INT COMMENT 'status',
  `create_time` TIMESTAMP COMMENT 'create time',
  `modify_time` TIMESTAMP COMMENT 'update time',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=product.prod_common_config（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
