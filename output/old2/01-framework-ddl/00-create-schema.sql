-- old2：只保留出湖所需的 framework 对象（入湖相关表已随入湖层移除）
-- 幂等，可重复执行

CREATE SCHEMA IF NOT EXISTS bme;
CREATE SCHEMA IF NOT EXISTS parms;
CREATE SCHEMA IF NOT EXISTS framework;  -- 连接配置 / 出湖映射

-- 连接表：逻辑库 → 各环境物理库。作业只认 logical_db，环境差异全部收敛在这里。
-- 换库（如 trans 从 rwsdb_uat_trans 搬到 transactiondb_new）只改这张表，不改脚本。
CREATE TABLE IF NOT EXISTS framework.t_connection (
  env          STRING NOT NULL COMMENT 'sit / uat / prd',
  logical_db   STRING NOT NULL COMMENT 'agent / user / payment / product / transaction',
  physical_db  STRING NOT NULL COMMENT '实际 MySQL 库名',
  host         STRING NOT NULL,
  port         INT    NOT NULL,
  user_name    STRING NOT NULL,
  key_vault    STRING NOT NULL COMMENT '存放密码的 Key Vault 名（按环境不同）',
  secret_name  STRING NOT NULL COMMENT 'Key Vault 里的密码 secret 名',
  jdbc_options STRING COMMENT '额外 JDBC 参数，如 useSSL=false',
  is_enabled   BOOLEAN NOT NULL
) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');

-- 出湖映射：湖内哪张表写到 MySQL 哪个库的哪张表。作业只认 mapping_key。
CREATE TABLE IF NOT EXISTS framework.t_export_mapping (
  env            STRING NOT NULL COMMENT '环境',
  mapping_key    STRING NOT NULL COMMENT '作业键，如 G001',
  source_schema  STRING NOT NULL COMMENT '湖内 schema',
  source_table   STRING NOT NULL COMMENT '湖内表（gold_report_*）',
  target_db      STRING NOT NULL COMMENT 'MySQL 库名，SIT 为 bmereport',
  target_table   STRING NOT NULL COMMENT 'MySQL 表名，报表表名 + _mf',
  column_count   INT COMMENT '契约列数，写入时校验',
  is_enabled     BOOLEAN NOT NULL
) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
