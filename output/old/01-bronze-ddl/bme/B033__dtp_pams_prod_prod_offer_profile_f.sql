-- ---------------------------------------------------------------------------
-- key      : B033
-- job      : dtp_pams_prod_prod_offer_profile_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_product_prod_offer_profile
-- source   : logical_db=product  mysql_table=prod_offer_profile
-- source(uat): productdb_new.prod_offer_profile
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 26  (24 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_product_prod_offer_profile (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `offer_no` STRING COMMENT '[NOT NULL] offer no',
  `offer_type` STRING COMMENT '[NOT NULL] offer type',
  `offer_name` STRING COMMENT 'offer name',
  `status` STRING COMMENT '[NOT NULL] status',
  `content_id` STRING COMMENT 'content id',
  `create_time` TIMESTAMP COMMENT '[NOT NULL]',
  `valid_date_from` TIMESTAMP,
  `valid_date_to` TIMESTAMP,
  `publish_time` TIMESTAMP,
  `unpublish_time` TIMESTAMP,
  `create_by` STRING,
  `pre_price` DECIMAL(8,2) COMMENT 'pre price calculate by job',
  `offer_identifier` STRING,
  `publish_flag` STRING,
  `advance_valid_date_from` TIMESTAMP,
  `advance_valid_date_to` TIMESTAMP,
  `update_time` TIMESTAMP,
  `offer_mask` STRING,
  `finished` STRING,
  `offer_description` STRING,
  `sale_start_date` TIMESTAMP,
  `sale_end_date` TIMESTAMP,
  `ticket_from` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=product.prod_offer_profile（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
