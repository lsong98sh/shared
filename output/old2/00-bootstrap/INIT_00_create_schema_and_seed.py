# ---------------------------------------------------------------------------
# INIT_00 · 建 schema + 灌连接配置 + 建框架表
# 一次性执行；幂等（CREATE IF NOT EXISTS + 先删后插）
# ---------------------------------------------------------------------------
# 由 tools/gen_bootstrap.py 生成。前置：已把 PAMS_LH_SIT 设为本 notebook 的默认湖。
# ---------------------------------------------------------------------------

import re

ENV = "sit"          # 目前只有 sit

def run_script(spark, text):
    """按顶层分号切句并逐条执行（跳过注释行）。"""
    text = "\n".join(l for l in text.splitlines() if not l.strip().startswith("--"))
    buf, quote, done = [], None, []
    for ch in text:
        if quote:
            buf.append(ch)
            if ch == quote:
                quote = None
            continue
        if ch in "'\"":
            quote = ch
        if ch == ";":
            s = "".join(buf).strip()
            if s:
                done.append(s)
            buf = []
            continue
        buf.append(ch)
    s = "".join(buf).strip()
    if s:
        done.append(s)

    for stmt in done:
        spark.sql(stmt)
    print(f"  执行 {len(done)} 条语句")

CREATE_SCHEMA_SQL = r"""
-- 建 lakehouse schema（Fabric 中每个 schema 对应 lakehouse 的 Tables/<schema>）
-- 幂等，可重复执行

CREATE SCHEMA IF NOT EXISTS bme;
CREATE SCHEMA IF NOT EXISTS parms;

CREATE SCHEMA IF NOT EXISTS framework;  -- 控制表 / 审计表

-- 框架表：入湖水位与 schema 漂移审计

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

-- 表映射：哪张表在哪个库、落到湖内哪个 schema/表。作业只认 mapping_key。
-- 「某些表在库1、某些表在库2」只改这张表的 logical_db，不改生成物。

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
"""

SEED_SQL = r"""
-- 连接表种子数据：只填 logical_db → physical_db / host 的对应关系。
-- 密码不在表里，只记 Key Vault 的 secret 名（作业运行期 getSecret 取）。
-- 幂等：先删后插，重复执行安全。

DELETE FROM framework.t_connection;

INSERT INTO framework.t_connection VALUES ('sit', 'agent', 'rwsdb_sit_agent', '10.243.110.87', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-agent', 'useSSL=true&serverTimezone=Asia/Singapore', true);
INSERT INTO framework.t_connection VALUES ('sit', 'payment', 'bmepaymentsit', '10.248.194.55', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-payment', 'useSSL=true&serverTimezone=Asia/Singapore', true);
INSERT INTO framework.t_connection VALUES ('sit', 'product', 'bme-product-migration-test', '10.248.194.55', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-product', 'useSSL=true&serverTimezone=Asia/Singapore', true);
INSERT INTO framework.t_connection VALUES ('sit', 'report', 'bmereport', '10.248.194.55', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-report', 'useSSL=true&serverTimezone=Asia/Singapore', true);
INSERT INTO framework.t_connection VALUES ('sit', 'transaction', 'bme-transaction-migration-test', '10.248.194.55', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-transaction', 'useSSL=true&serverTimezone=Asia/Singapore', true);
INSERT INTO framework.t_connection VALUES ('sit', 'user', 'rwsdb_sit_user', '10.243.110.87', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-user', 'useSSL=true&serverTimezone=Asia/Singapore', true);
"""

print(f"[bootstrap] env={ENV}")
run_script(spark, CREATE_SCHEMA_SQL)
print("  schema + 框架表就绪")

_run_seed = re.sub(r"'sit'", f"'{ENV}'", SEED_SQL)
run_script(spark, _run_seed)
print("  连接配置已灌入（host / secret 仍是 TODO，需按环境替换）")

print(spark.sql("SELECT env, logical_db, physical_db FROM framework.t_connection ORDER BY env, logical_db").show(50, False))
