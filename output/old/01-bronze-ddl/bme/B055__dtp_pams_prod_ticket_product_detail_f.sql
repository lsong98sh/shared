-- ---------------------------------------------------------------------------
-- key      : B055
-- job      : dtp_pams_prod_ticket_product_detail_f
-- layer    : bronze
-- variant  : legacy
-- target   : bme.bronze_raw_product_ticket_product_detail
-- source   : logical_db=product  mysql_table=ticket_product_detail
-- source(uat): productdb_new.ticket_product_detail
-- strategy : FULL_ONLY_NO_TS
-- columns  : 28  (26 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 FULL_ONLY_NO_TS，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bme.bronze_raw_product_ticket_product_detail (
  `id` BIGINT COMMENT '[PK/NOT NULL] id',
  `plu_code` STRING COMMENT '[NOT NULL] plu_code',
  `plu_name` STRING COMMENT '[NOT NULL] plu_name',
  `plu_desc` STRING COMMENT '[NOT NULL] plu_desc',
  `ticket_type` STRING COMMENT 'ticket_type',
  `ticket_sub_type` STRING COMMENT '[NOT NULL] plu_type',
  `theme_park` STRING,
  `age_group` STRING COMMENT 'age_group',
  `age_sub_group_id` STRING COMMENT 'age_sub_group_id',
  `validity` INT COMMENT '[NOT NULL]',
  `validity_to_date` TIMESTAMP COMMENT 'validity_to_date',
  `validity_desc` STRING COMMENT 'validity desc',
  `sale_start_date` TIMESTAMP COMMENT 'sale_start_date',
  `sale_end_date` TIMESTAMP COMMENT 'sale_end_date',
  `status` BYTE COMMENT '[NOT NULL] status',
  `package_plu_code` STRING,
  `bme_product_no` STRING COMMENT '[NOT NULL] Bme product number',
  `origin_id` STRING COMMENT '[NOT NULL] Bme product number',
  `created_time` TIMESTAMP COMMENT '[NOT NULL]',
  `modify_time` TIMESTAMP COMMENT '[NOT NULL]',
  `origin_plu_kind` STRING,
  `update_flag` BYTE,
  `admission` STRING,
  `event_code` STRING,
  `group_ticket` STRING,
  `max_group_admits` INT,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=product.ticket_product_detail（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: FULL_ONLY_NO_TS
