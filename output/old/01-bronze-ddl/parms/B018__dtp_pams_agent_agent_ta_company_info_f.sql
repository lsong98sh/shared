-- ---------------------------------------------------------------------------
-- key      : B018
-- job      : dtp_pams_agent_agent_ta_company_info_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_ta_company_info
-- source   : logical_db=agent  mysql_table=agent_ta_company_info
-- source(uat): rwsdb_uat_agent.agent_ta_company_info
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 31  (29 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_agent_agent_ta_company_info (
  `id` BIGINT COMMENT '[PK/NOT NULL]',
  `ta_id` BIGINT COMMENT '[NOT NULL] TA Id',
  `company_name` STRING,
  `registration_no` STRING,
  `organization_role` STRING COMMENT '01: OTA/ 02: Wholesaler/ 03: Tour Operator/ 04: Retail agent',
  `incorporation_date` DATE,
  `country` STRING,
  `city` STRING,
  `address` STRING,
  `postal_code` STRING,
  `travel_agent_no` STRING COMMENT ' if country is Singapore, STB Travel Agent License number is Mandatory',
  `gst_reg_no` STRING,
  `gst_effective_date` DATE,
  `category` STRING,
  `customer_group` STRING,
  `market` STRING,
  `sales_person` STRING,
  `effective_date` DATE,
  `end_date` DATE,
  `settlement_cycle` STRING COMMENT '01:quarter  02:month',
  `settlement_value` INT,
  `apply_ar_account` STRING COMMENT 'Y or N',
  `create_time` TIMESTAMP COMMENT '[NOT NULL]',
  `update_time` TIMESTAMP,
  `galaxy_customer_id` STRING,
  `remark` STRING COMMENT 'remark',
  `sales_product` STRING COMMENT '01: HOTEL 02: ATTRACTIONS',
  `notification_ids` STRING,
  `action_by` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=agent.agent_ta_company_info（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
