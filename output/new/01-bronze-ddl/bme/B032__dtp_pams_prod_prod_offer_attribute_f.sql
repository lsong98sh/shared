-- ---------------------------------------------------------------------------
-- key      : B032
-- job      : dtp_pams_prod_prod_offer_attribute_f
-- layer    : bronze
-- variant  : new
-- target   : bme.bronze_raw_product_prod_offer_attribute
-- source   : logical_db=product  mysql_table=prod_offer_attribute
-- source(uat): productdb_new.prod_offer_attribute
-- strategy : WATERMARK_INSERT_ONLY
-- columns  : 9  (7 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_INSERT_ONLY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_product_prod_offer_attribute (
  `attr_id` BIGINT COMMENT '[PK/NOT NULL]',
  `offer_no` STRING COMMENT '[NOT NULL] offer no',
  `attr_name` STRING COMMENT 'attr name',
  `attr_group` STRING COMMENT 'attr group',
  `attr_value` STRING COMMENT 'attr value',
  `create_time` TIMESTAMP COMMENT '[NOT NULL]',
  `prod_no` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=product.prod_offer_attribute（variant=new）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): attr_id
-- 增量策略: WATERMARK_INSERT_ONLY
