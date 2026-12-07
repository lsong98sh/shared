# ---------------------------------------------------------------------------
# key      : G001
# job      : pams_report_AttractionsSalesReport_rws
# layer    : export
# variant  : legacy
# source   : parms.gold_report_bmereport_report_attractions_sales
# target   : bmereport.report_attractions_sales_mf
# columns  : 83  (按契约列序写入，不按名匹配)
# ---------------------------------------------------------------------------
# 由 tools/gen_report_layer.py 生成，请勿手改。
# 语义等价 DataX 的 truncate + insert：SaveMode.Overwrite + truncate=true
# （Spark 的 truncate 选项只在 overwrite 下生效，append 不会清表）。
# ---------------------------------------------------------------------------

# Parameters  (Fabric pipeline 通过 baseParameters 覆盖)
ENV         = "sit"
MAPPING_KEY = "G001"     # 到 framework.t_export_mapping 查源湖表 / 目标库表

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
_cols = ["id", "source", "country_of_residence", "pams_booking_id", "galaxy_order_id", "order_status", "order_date", "order_year", "order_month", "order_week", "order_day", "validity_start_date", "validity_start_year", "validity_start_quarter", "validity_start_month", "validity_start_week", "validity_start_day", "show_time", "pams_customer_id", "galaxy_customer_id", "customer_name", "category_type", "category_name", "customer_group", "customer_group_name", "account_manager", "ta_market", "ta_market_name", "plu", "plu_description", "offer_code", "item_description", "age_group", "quantity_ordered", "quantity_issued", "quantity_used", "ticket_balance", "no_of_tickets_expired", "unit_price", "total_amount_inc_gst", "total_amount_exc_gst", "fixed_commission_amount_excl_gst", "fixed_commission_gst", "fixed_commission_inc_gst", "net_sales_revenue", "commission_model", "theme_park", "day_admission", "ticket_type", "order_lead_time", "payment_mode", "delivery_method", "payment_date", "trans_month", "main_ta_id", "create_time", "update_time", "order_type", "sub_customer_name", "sub_customer_id", "offer_name", "offer_quantity_ordered", "offer_quantity_issued", "offer_unit_price", "total_amount_gst", "total_offer_amount_excl_gst", "total_offer_gst_amount", "total_offer_amount_incl_gst", "offer_commission_amount_excl_gst", "offer_commission_gst_amount", "offer_commission_amount_inc_gst", "payment_amount_by_plu", "settlement_type", "payment_reference_id", "invoice_no", "created_by", "user_role_for_created", "process_by", "user_role_for_process", "ta_reference_no", "theme_park_name", "trans_time", "gst_rate"]
_missing = [c for c in _cols if c not in df.columns]
if _missing:
    raise RuntimeError(f"gold 表缺列: {_missing}")
# 按契约列序（位置写入），并显式 cast 到目标类型
df = df.select(*[F.col(f"`{c}`").cast(t) for c, t in [("id", "BIGINT"), ("source", "STRING"), ("country_of_residence", "STRING"), ("pams_booking_id", "STRING"), ("galaxy_order_id", "STRING"), ("order_status", "STRING"), ("order_date", "TIMESTAMP"), ("order_year", "INT"), ("order_month", "STRING"), ("order_week", "STRING"), ("order_day", "STRING"), ("validity_start_date", "TIMESTAMP"), ("validity_start_year", "INT"), ("validity_start_quarter", "STRING"), ("validity_start_month", "STRING"), ("validity_start_week", "STRING"), ("validity_start_day", "STRING"), ("show_time", "TIMESTAMP"), ("pams_customer_id", "STRING"), ("galaxy_customer_id", "STRING"), ("customer_name", "STRING"), ("category_type", "STRING"), ("category_name", "STRING"), ("customer_group", "STRING"), ("customer_group_name", "STRING"), ("account_manager", "STRING"), ("ta_market", "STRING"), ("ta_market_name", "STRING"), ("plu", "STRING"), ("plu_description", "STRING"), ("offer_code", "STRING"), ("item_description", "STRING"), ("age_group", "STRING"), ("quantity_ordered", "INT"), ("quantity_issued", "INT"), ("quantity_used", "INT"), ("ticket_balance", "INT"), ("no_of_tickets_expired", "INT"), ("unit_price", "DECIMAL(20,2)"), ("total_amount_inc_gst", "DECIMAL(20,2)"), ("total_amount_exc_gst", "DECIMAL(20,2)"), ("fixed_commission_amount_excl_gst", "DECIMAL(20,2)"), ("fixed_commission_gst", "DECIMAL(20,2)"), ("fixed_commission_inc_gst", "DECIMAL(20,2)"), ("net_sales_revenue", "DECIMAL(20,2)"), ("commission_model", "STRING"), ("theme_park", "STRING"), ("day_admission", "STRING"), ("ticket_type", "STRING"), ("order_lead_time", "INT"), ("payment_mode", "STRING"), ("delivery_method", "STRING"), ("payment_date", "TIMESTAMP"), ("trans_month", "INT"), ("main_ta_id", "BIGINT"), ("create_time", "TIMESTAMP"), ("update_time", "TIMESTAMP"), ("order_type", "STRING"), ("sub_customer_name", "STRING"), ("sub_customer_id", "STRING"), ("offer_name", "STRING"), ("offer_quantity_ordered", "INT"), ("offer_quantity_issued", "INT"), ("offer_unit_price", "DECIMAL(20,2)"), ("total_amount_gst", "DECIMAL(20,2)"), ("total_offer_amount_excl_gst", "DECIMAL(20,2)"), ("total_offer_gst_amount", "DECIMAL(20,2)"), ("total_offer_amount_incl_gst", "DECIMAL(20,2)"), ("offer_commission_amount_excl_gst", "DECIMAL(20,2)"), ("offer_commission_gst_amount", "DECIMAL(20,2)"), ("offer_commission_amount_inc_gst", "DECIMAL(20,2)"), ("payment_amount_by_plu", "DECIMAL(20,2)"), ("settlement_type", "STRING"), ("payment_reference_id", "STRING"), ("invoice_no", "STRING"), ("created_by", "STRING"), ("user_role_for_created", "STRING"), ("process_by", "STRING"), ("user_role_for_process", "STRING"), ("ta_reference_no", "STRING"), ("theme_park_name", "STRING"), ("trans_time", "TIMESTAMP"), ("gst_rate", "STRING")]])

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
_post = """INSERT INTO report_common_config (TYPE, TYPE_NAME, sub_type,sub_type_name, ITEM, ITEM_NAME, ITEM_VALUE, STAFF_ID, STAFF_NAME, STATUS, CREATE_TIME) 
VALUES ('12', 'DME synchronization flag', '53','AttractionsSalesReport', '{BIZDATE}', 'Attractions Sales Report is complete', '1', '999', 'CXM', 0, now());""".replace('{BIZDATE}', _bizdate).replace('report_common_config', 'report_common_config_mf')
_conn = spark._jvm.java.sql.DriverManager  # noqa: F841  (占位，实际用 JDBC 执行)
print('postSql 待执行:', _post[:120])

