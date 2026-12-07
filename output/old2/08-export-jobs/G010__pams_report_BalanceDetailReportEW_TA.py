# ---------------------------------------------------------------------------
# key      : G010
# job      : pams_report_BalanceDetailReportEW_TA
# layer    : export
# variant  : legacy
# source   : parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta
# target   : bmereport.report_ta_ewallet_account_balance_detail_ta_mf
# columns  : 31  (按契约列序写入，不按名匹配)
# ---------------------------------------------------------------------------
# 由 tools/gen_report_layer.py 生成，请勿手改。
# 语义等价 DataX 的 truncate + insert：SaveMode.Overwrite + truncate=true
# （Spark 的 truncate 选项只在 overwrite 下生效，append 不会清表）。
# ---------------------------------------------------------------------------

# Parameters  (Fabric pipeline 通过 baseParameters 覆盖)
ENV         = "sit"
MAPPING_KEY = "G010"     # 到 framework.t_export_mapping 查源湖表 / 目标库表

import datetime as dt
from pyspark.sql import functions as F

# --- 出湖映射：源湖表、目标库、目标表 全部来自配置表，代码里不写死 --------
_m = (spark.sql(f"""
    SELECT source_schema, source_table, target_db, target_table
    FROM framework.t_export_mapping
    WHERE env = '{ENV}' AND mapping_key = '{MAPPING_KEY}' AND is_enabled
""").first())
if _m is None:
    raise RuntimeError(
        f"framework.t_export_mapping 缺少 env={ENV} mapping_key={MAPPING_KEY} 的配置")

SOURCE_SCHEMA, SOURCE_TABLE, TARGET_DB, TARGET_TABLE = _m
SOURCE = f"{SOURCE_SCHEMA}.{SOURCE_TABLE}"

_row = (spark.sql(f"""
    SELECT host, port, user_name, key_vault, secret_name, jdbc_options
    FROM framework.t_connection
    WHERE env = '{ENV}' AND logical_db = 'report' AND is_enabled
""").first())
if _row is None:
    raise RuntimeError(f"framework.t_connection 缺少 env={ENV} logical_db=report 的配置")

HOST, PORT, DB_USER, KEY_VAULT, SECRET, OPTS = _row
JDBC_URL = f"jdbc:mysql://{HOST}:{PORT}/{TARGET_DB}?{OPTS or ''}"
DB_PWD = mssparkutils.credentials.getSecret(KEY_VAULT, SECRET)

# --- 1 读 gold ---
df = spark.table(SOURCE)
_cols = ["id", "transaction_date", "transaction_month", "transaction_type", "invoice_date", "invoice_number", "pams_order_no", "galaxy_order_no", "invoice_amount_exc_gst", "invoice_gst_amount", "invoice_amount_inc_gst", "ta_reference_no", "main_ta_id", "create_time", "update_time", "commission_amount_exc_gst", "commission_gst_amount", "commission_amount_inc_gst", "closing_balance", "threshold", "opening_balance", "customer_name", "pams_customer_id", "account_book_flow_id", "tax_invoice_or_credit_note_no", "admin_fee_exc_gst", "admin_fee_gst", "admin_fee_inc_gst", "trans_time", "relation_no", "gst_rate"]
_missing = [c for c in _cols if c not in df.columns]
if _missing:
    raise RuntimeError(f"gold 表缺列: {_missing}")
# 按契约列序（位置写入），并显式 cast 到目标类型
df = df.select(*[F.col(f"`{c}`").cast(t) for c, t in [("id", "BIGINT"), ("transaction_date", "TIMESTAMP"), ("transaction_month", "INT"), ("transaction_type", "STRING"), ("invoice_date", "TIMESTAMP"), ("invoice_number", "STRING"), ("pams_order_no", "STRING"), ("galaxy_order_no", "STRING"), ("invoice_amount_exc_gst", "DECIMAL(20,2)"), ("invoice_gst_amount", "DECIMAL(20,2)"), ("invoice_amount_inc_gst", "DECIMAL(20,2)"), ("ta_reference_no", "STRING"), ("main_ta_id", "BIGINT"), ("create_time", "TIMESTAMP"), ("update_time", "TIMESTAMP"), ("commission_amount_exc_gst", "DECIMAL(20,2)"), ("commission_gst_amount", "DECIMAL(20,2)"), ("commission_amount_inc_gst", "DECIMAL(20,2)"), ("closing_balance", "DECIMAL(20,2)"), ("threshold", "DECIMAL(20,2)"), ("opening_balance", "DECIMAL(20,2)"), ("customer_name", "STRING"), ("pams_customer_id", "STRING"), ("account_book_flow_id", "BIGINT"), ("tax_invoice_or_credit_note_no", "STRING"), ("admin_fee_exc_gst", "DECIMAL(20,2)"), ("admin_fee_gst", "DECIMAL(20,2)"), ("admin_fee_inc_gst", "DECIMAL(20,2)"), ("trans_time", "TIMESTAMP"), ("relation_no", "STRING"), ("gst_rate", "STRING")]])

_src_rows = df.count()
print(f"{SOURCE} -> {TARGET_DB}.{TARGET_TABLE}  行数 {_src_rows}")

# --- 2 truncate + insert ---
(df.write.format("jdbc")
   .option("url", JDBC_URL)
   .option("dbtable", f"`{TARGET_TABLE}`")
   .option("user", DB_USER).option("password", DB_PWD)
   .option("driver", "com.mysql.cj.jdbc.Driver")
   .option("truncate", "true")
   .option("batchsize", "5000")
   .option("isolationLevel", "READ_COMMITTED")
   .mode("overwrite")
   .save())

# --- 3 行数校验（不一致立即失败，不进入下一张）---
_chk = (spark.read.format("jdbc")
        .option("url", JDBC_URL).option("dbtable", f"(SELECT COUNT(*) AS c FROM `{TARGET_TABLE}`) q")
        .option("user", DB_USER).option("password", DB_PWD).load()).first()["c"]
if _chk != _src_rows:
    raise RuntimeError(f"行数校验失败: gold={_src_rows} mysql={_chk}")
print(f"OK {TARGET_DB}.{TARGET_TABLE} = {_chk} 行")

