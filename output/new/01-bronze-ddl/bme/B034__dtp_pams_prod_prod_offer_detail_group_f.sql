-- ---------------------------------------------------------------------------
-- key      : B034
-- job      : dtp_pams_prod_prod_offer_detail_group_f
-- layer    : bronze
-- variant  : new
-- target   : bme.bronze_raw_product_prod_offer_detail_group
-- source   : logical_db=product  mysql_table=prod_offer_detail_group
-- source(uat): productdb_new.prod_offer_detail_group
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 10  (8 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_product_prod_offer_detail_group (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `offer_no` STRING,
  `group_name` STRING,
  `group_type` STRING,
  `min_quantity` BIGINT,
  `max_quantity` BIGINT,
  `create_time` TIMESTAMP,
  `update_time` TIMESTAMP,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=product.prod_offer_detail_group（variant=new）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
