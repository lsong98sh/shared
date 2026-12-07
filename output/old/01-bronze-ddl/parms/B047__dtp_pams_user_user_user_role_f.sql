-- ---------------------------------------------------------------------------
-- key      : B047
-- job      : dtp_pams_user_user_user_role_f
-- layer    : bronze
-- variant  : legacy
-- target   : parms.bronze_raw_user_user_user_role
-- source   : logical_db=user  mysql_table=user_user_role
-- source(uat): rwsdb_uat_user.user_user_role
-- strategy : FULL_ONLY_NO_PK
-- columns  : 4  (2 源列 + 2 框架列)
-- note     : 列名小写、保持源列序；PK 仅记录，Delta 不强制
-- note     : 无主键，禁止 MERGE；只能全量覆盖（CREATE OR REPLACE）或 append
-- note     : 表名用逻辑域，不含环境；物理库由 framework.t_connection 在运行期解析
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.bronze_raw_user_user_user_role (
  `user_code` STRING COMMENT '[NOT NULL]',
  `role_code` STRING COMMENT '[NOT NULL]',
  `_ingested_at` TIMESTAMP COMMENT '框架列：本轮入湖时间',
  `_batch_id` STRING COMMENT '框架列：本轮批次号（pipeline run id）'
)
USING DELTA
COMMENT 'bronze 源表镜像 logical=user.user_user_role（variant=legacy）'
TBLPROPERTIES (
  'delta.columnMapping.mode' = 'name',
  'delta.enableChangeDataFeed' = 'false',
  'delta.autoOptimize.optimizeWrite' = 'true'
);

-- MERGE key: 无主键 → 只能全量 overwrite，禁止 MERGE
-- 增量策略: FULL_ONLY_NO_PK
