# ---------------------------------------------------------------------------
# key      : G017
# job      : pams_report_FixedCommissionReport_rws
# layer    : export
# variant  : legacy
# source   : parms.gold_report_bmereport_report_fixed_commission
# target   : bmereport.report_fixed_commission_mf
# columns  : 69  (按契约列序写入，不按名匹配)
# ---------------------------------------------------------------------------
# 由 tools/gen_report_layer.py 生成，请勿手改。
# 语义等价 DataX 的 truncate + insert：SaveMode.Overwrite + truncate=true
# （Spark 的 truncate 选项只在 overwrite 下生效，append 不会清表）。
# ---------------------------------------------------------------------------

# Parameters  (Fabric pipeline 通过 baseParameters 覆盖)
ENV         = "sit"
MAPPING_KEY = "G017"     # 到 framework.t_export_mapping 查源湖表 / 目标库表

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
_cols = ["id", "source", "transaction_date", "transaction_month", "country_of_residence", "category_type", "category_name", "customer_group", "customer_group_name", "customer_name", "people_soft_customer_id", "pams_customer_id", "galaxy_customer_id", "gst_indicator", "commissionable_ta", "pams_booking_id", "galaxy_order_id", "attraction", "confirmation_commission_no", "bci_no", "pcc_no", "plu", "plu_description", "offer_code", "item_description", "age_group", "invoice_amount_excl_gst", "gst_amount", "invoice_amount_incl_gst", "ticket_validity_start_date", "ticket_quantity", "commission_amount_excl_gst", "commission_gst_amount", "commission_amount_inc_gst", "commission_payment_date", "commission_payment_id", "commission_payment_type", "payment_mode", "payment_amount", "payment_amount_per_ticket", "commission_rate_per_ticket_inc_gst", "commission_type", "commission_speed_type_key", "gst_speed_type_key", "theme_park", "account_book_id", "main_ta_id", "create_time", "update_time", "sub_customer_name", "sub_customer_id", "offer_name", "total_amount_excl_gst", "total_gst_amount", "total_amount_incl_gst", "order_type", "order_status", "offer_quantity", "offer_commission_amount_excl_gst", "offer_commission_gst_amount", "offer_commission_amount_inc_gst", "payment_amount_by_plu", "offer_price", "commission_rate_per_offer_inc_gst", "theme_park_name", "invoice_no", "order_date", "relation_no", "gst_rate"]
_missing = [c for c in _cols if c not in df.columns]
if _missing:
    raise RuntimeError(f"gold 表缺列: {_missing}")
# 按契约列序（位置写入），并显式 cast 到目标类型
df = df.select(*[F.col(f"`{c}`").cast(t) for c, t in [("id", "BIGINT"), ("source", "STRING"), ("transaction_date", "TIMESTAMP"), ("transaction_month", "INT"), ("country_of_residence", "STRING"), ("category_type", "STRING"), ("category_name", "STRING"), ("customer_group", "STRING"), ("customer_group_name", "STRING"), ("customer_name", "STRING"), ("people_soft_customer_id", "STRING"), ("pams_customer_id", "STRING"), ("galaxy_customer_id", "STRING"), ("gst_indicator", "STRING"), ("commissionable_ta", "STRING"), ("pams_booking_id", "STRING"), ("galaxy_order_id", "STRING"), ("attraction", "STRING"), ("confirmation_commission_no", "STRING"), ("bci_no", "STRING"), ("pcc_no", "STRING"), ("plu", "STRING"), ("plu_description", "STRING"), ("offer_code", "STRING"), ("item_description", "STRING"), ("age_group", "STRING"), ("invoice_amount_excl_gst", "DECIMAL(20,2)"), ("gst_amount", "DECIMAL(20,2)"), ("invoice_amount_incl_gst", "DECIMAL(20,2)"), ("ticket_validity_start_date", "TIMESTAMP"), ("ticket_quantity", "INT"), ("commission_amount_excl_gst", "DECIMAL(20,2)"), ("commission_gst_amount", "DECIMAL(20,2)"), ("commission_amount_inc_gst", "DECIMAL(20,2)"), ("commission_payment_date", "TIMESTAMP"), ("commission_payment_id", "STRING"), ("commission_payment_type", "STRING"), ("payment_mode", "STRING"), ("payment_amount", "DECIMAL(20,2)"), ("payment_amount_per_ticket", "DECIMAL(20,2)"), ("commission_rate_per_ticket_inc_gst", "DECIMAL(20,2)"), ("commission_type", "STRING"), ("commission_speed_type_key", "STRING"), ("gst_speed_type_key", "STRING"), ("theme_park", "STRING"), ("account_book_id", "BIGINT"), ("main_ta_id", "BIGINT"), ("create_time", "TIMESTAMP"), ("update_time", "TIMESTAMP"), ("sub_customer_name", "STRING"), ("sub_customer_id", "STRING"), ("offer_name", "STRING"), ("total_amount_excl_gst", "DECIMAL(20,2)"), ("total_gst_amount", "DECIMAL(20,2)"), ("total_amount_incl_gst", "DECIMAL(20,2)"), ("order_type", "STRING"), ("order_status", "STRING"), ("offer_quantity", "INT"), ("offer_commission_amount_excl_gst", "DECIMAL(20,2)"), ("offer_commission_gst_amount", "DECIMAL(20,2)"), ("offer_commission_amount_inc_gst", "DECIMAL(20,2)"), ("payment_amount_by_plu", "DECIMAL(20,2)"), ("offer_price", "DECIMAL(20,2)"), ("commission_rate_per_offer_inc_gst", "DECIMAL(20,2)"), ("theme_park_name", "STRING"), ("invoice_no", "STRING"), ("order_date", "TIMESTAMP"), ("relation_no", "STRING"), ("gst_rate", "STRING")]])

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
# --- 4 postSql（写完成标志）。目标表加 _mf，且必须在本表写入成功之后 ---
_bizdate = spark.conf.get('bizdate', __import__('datetime').datetime.now().strftime('%Y%m%d'))
_post = """delete from report_common_config where sub_type = 52 and sub_type_name ='FixedCommissionReport' and item = '{BIZDATE}'; 

INSERT INTO report_common_config (TYPE, TYPE_NAME, sub_type,sub_type_name, ITEM, ITEM_NAME, ITEM_VALUE, STAFF_ID, STAFF_NAME, STATUS, CREATE_TIME) 
VALUES ('12', 'DME synchronization flag', '52','FixedCommissionReport', '{BIZDATE}', 'Fixed Commission Report is complete', '1', '999', 'CXM', 0, now());""".replace('{BIZDATE}', _bizdate).replace('report_common_config', 'report_common_config_mf')
_conn = spark._jvm.java.sql.DriverManager  # noqa: F841  (占位，实际用 JDBC 执行)
print('postSql 待执行:', _post[:120])

