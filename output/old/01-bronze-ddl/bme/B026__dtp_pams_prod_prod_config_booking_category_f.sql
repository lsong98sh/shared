-- ---------------------------------------------------------------------------
-- key      : B026
-- job      : dtp_pams_prod_prod_config_booking_category_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_product_prod_config_booking_category
-- source   : logical_db=product  mysql_table=prod_config_booking_category
-- source(uat): productdb_new.prod_config_booking_category
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 12  (10 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_product_prod_config_booking_category (
  `id` BIGINT COMMENT '[PK/NOT NULL] ID',
  `booking_category_code` STRING COMMENT '[NOT NULL] BOOKING_CATEGORY_CODE',
  `booking_category_name` STRING COMMENT '[NOT NULL] BOOKING_CATEGORY_NAME',
  `booking_category_desc` STRING COMMENT 'BOOKING_CATEGORY_DESC',
  `status` STRING COMMENT '[NOT NULL] Active/InActive',
  `dis_order` INT COMMENT 'DIS_ORDER',
  `create_time` TIMESTAMP COMMENT 'CREATE_TIME',
  `update_time` TIMESTAMP COMMENT 'UPDATE_TIME',
  `booking_category_type` STRING COMMENT '[NOT NULL] Booking Category Type',
  `peak_period_show` INT COMMENT '[NOT NULL]',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=product.prod_config_booking_category（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
