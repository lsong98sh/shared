-- ---------------------------------------------------------------------------
-- key      : B046
-- job      : dtp_pams_user_user_role_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_user_user_role
-- source   : logical_db=user  mysql_table=user_role
-- source(uat): rwsdb_uat_user.user_role
-- strategy : WATERMARK_MERGE_VERIFY
-- columns  : 14  (12 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 增量策略 WATERMARK_MERGE_VERIFY，按主键 MERGE
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_user_user_role (
  `id` BIGINT COMMENT '[PK/NOT NULL] PRIMARY KEY',
  `role_code` STRING COMMENT '[NOT NULL]',
  `role_name` STRING COMMENT '[NOT NULL] ROLE NAME',
  `role_type` STRING COMMENT '[NOT NULL] 01.RWS ROLE 02.TA ROLE 03.SUB TA ROLE',
  `access_token_valid_second` BIGINT COMMENT 'ACCESS TOKEN,UNIT: SECONDS',
  `refresh_token_valid_second` BIGINT COMMENT 'REFRESH TOKEN,UNIT: SECONDS',
  `remarks` STRING COMMENT 'REMARKS',
  `status` STRING COMMENT '00:effective , 99:ineffective',
  `created_date` TIMESTAMP COMMENT '[NOT NULL] CREATE TIME',
  `update_date` TIMESTAMP COMMENT 'UPDATE TIME',
  `two_factor_auth` STRING COMMENT 'two factor auth',
  `create_by` STRING,
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=user.user_role（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key (PK): id
-- 增量策略: WATERMARK_MERGE_VERIFY
