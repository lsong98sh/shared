-- ---------------------------------------------------------------------------
-- key      : B031
-- job      : dtp_pams_prod_prod_galaxy_sub_item_plu_f
-- layer    : bronze
-- variant  : new
-- target   : bme.bronze_raw_product_prod_galaxy_sub_item_plu
-- source   : logical_db=product  mysql_table=prod_galaxy_sub_item_plu
-- source(uat): productdb_new.prod_galaxy_sub_item_plu
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 34  (32 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_product_prod_galaxy_sub_item_plu (
  `id` BIGINT COMMENT '[PK/NOT NULL] ID',
  `package_plu_code` STRING COMMENT '[NOT NULL] PACKAGE_PLU_CODE',
  `plu_code` STRING COMMENT '[NOT NULL] plu_code',
  `program_id` STRING COMMENT 'PROGRAM_ID',
  `created_time` TIMESTAMP COMMENT '[NOT NULL] CREATE_TIME',
  `modify_time` TIMESTAMP COMMENT 'MODIFY_TIME',
  `plu_name` STRING COMMENT '[NOT NULL] plu_name',
  `plu_desc` STRING COMMENT '[NOT NULL] plu_desc',
  `ticket_sub_type` STRING COMMENT '[NOT NULL] plu_type',
  `ticket_type` STRING COMMENT 'ticket_type',
  `age_group` STRING COMMENT 'age_group',
  `unit_price` DECIMAL(16,2) COMMENT 'unit_price',
  `validity` INT COMMENT 'validity day',
  `sale_start_date` TIMESTAMP COMMENT 'sale_start_date',
  `sale_end_date` TIMESTAMP COMMENT 'sale_end_date',
  `status` BYTE COMMENT '[NOT NULL] status',
  `plu_version` BIGINT COMMENT 'plu_version',
  `alternative_plu_code` STRING COMMENT 'Alternative PLU CODE',
  `update_flag` BYTE COMMENT '[NOT NULL] update flag',
  `validity_desc` STRING COMMENT 'validity desc',
  `future_flag` STRING COMMENT 'future_flag',
  `gst` DECIMAL(4,2) COMMENT 'GST',
  `effective_day` TIMESTAMP COMMENT 'effective_day',
  `admission` STRING COMMENT 'admission',
  `theme_park` STRING,
  `event_type_id` STRING COMMENT 'event_type_id',
  `origin_plu_kind` STRING COMMENT 'origin plu kind',
  `item_qty` BIGINT COMMENT 'item qty',
  `validity_to_date` TIMESTAMP COMMENT 'validity_to_date',
  `plu_type` STRING COMMENT 'plu_type',
  `max_group_admits` BIGINT COMMENT 'max_group_admits',
  `age_sub_group_id` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=product.prod_galaxy_sub_item_plu（variant=new）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
