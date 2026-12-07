# ---------------------------------------------------------------------------
# key      : B037
# job      : dtp_pams_report_report_fixed_commission_support_f_prd
# layer    : bronze
# variant  : new
# target   : bme.bronze_raw_report_report_fixed_commission_support
# source   : logical_db=report  mysql_table=report_fixed_commission_support
# mode     : watermark_merge
# strategy : WATERMARK_MERGE_VERIFY
# watermark: update_time
# pk       : id, transaction_month
# columns  : 70  (源列，另加 _ingested_at / _batch_id)
# ---------------------------------------------------------------------------
# 由 tools/gen_bronze_jobs.py 生成，请勿手改。
# 环境无关：表名用逻辑域，物理库运行期从 framework.t_connection 解析。
# ---------------------------------------------------------------------------

# Parameters  (Fabric pipeline 通过 baseParameters 覆盖)
ENV         = "sit"          # 目前只有 sit
MAPPING_KEY = "B037"      # 到 framework.t_table_mapping 查：源库/源表/目标表/主键/水位/策略

# 逐列覆盖表达式（是 SQL 表达式，不便入库，留在代码里）
COL_OVERRIDE = {"trans_time": "case when `order_no` in ('BME220101001351') then '2022-01-27 14:00:00' when `order_no` in ('BME220727002731') then '2022-07-28 14:00:00' when `order_no` in ('BME220810002547') then '2022-08-11 14:00:00' when `order_no` in ('BME220812002866') then '2022-08-13 14:00:00' when `order_no` in ('220815001722') then '2022-08-16 14:00:00' when `order_no` in ('BME220815001723') then '2022-08-16 14:00:00' else `trans_time` end"}


# ===========================================================================
# 0  环境解析：逻辑库 -> 物理库 + 凭据
# ===========================================================================
from pyspark.sql import functions as F
import datetime as dt

_batch_id = spark.conf.get("ds_batch_id", "manual-" + dt.datetime.now().strftime("%Y%m%d%H%M%S"))

# --- 表映射：源库 / 源表 / 目标 schema / 目标表 全部来自配置表，代码里不写死 -------
_m = (spark.sql(f"""
    SELECT logical_db, source_table, target_schema, target_table,
           watermark_col, primary_keys, strategy, src_filter,
           num_partitions, reconcile
    FROM framework.t_table_mapping
    WHERE env = '{ENV}' AND mapping_key = '{MAPPING_KEY}' AND is_enabled
""").first())

if _m is None:
    raise RuntimeError(
        f"framework.t_table_mapping 缺少 env={ENV} mapping_key={MAPPING_KEY} 的配置")

(LOGICAL_DB, MYSQL_TABLE, TARGET_SCHEMA, TARGET_TABLE,
 WATERMARK_COL, _pk, _STRATEGY, SRC_FILTER,
 NUM_PARTITIONS, RECONCILE) = _m

# 配置里存的是策略码（T1–T6），落地要的是实现名；这里做唯一一次归一化。
_MODE_BY_STRATEGY = {
    "WATERMARK_MERGE":         "watermark_merge",
    "WATERMARK_MERGE_VERIFY":  "watermark_merge",
    "WATERMARK_CANDIDATE":     "watermark_merge",
    "WATERMARK_INSERT_ONLY":   "watermark_merge",
    "FULL_ONLY_NO_TS":         "full_overwrite",
    "FULL_ONLY_NO_PK":         "full_overwrite",
}
_S = str(_STRATEGY or "").strip().upper()
if _S not in _MODE_BY_STRATEGY:
    raise RuntimeError(
        f"未知 strategy={_STRATEGY!r}（mapping_key={MAPPING_KEY}），"
        f"可选：{sorted(_MODE_BY_STRATEGY)}")
MODE = _MODE_BY_STRATEGY[_S]

TARGET = f"{TARGET_SCHEMA}.{TARGET_TABLE}"          # $schema$_$table
PRIMARY_KEYS = [c.strip() for c in (_pk or "").split(",") if c.strip()]
NUM_PARTITIONS = int(NUM_PARTITIONS or 1)
RECONCILE = bool(RECONCILE)
SRC_FILTER = SRC_FILTER or ""

_row = (spark.sql(f"""
    SELECT physical_db, host, port, user_name, key_vault, secret_name, jdbc_options
    FROM framework.t_connection
    WHERE env = '{ENV}' AND logical_db = '{LOGICAL_DB}' AND is_enabled
""").first())

if _row is None:
    raise RuntimeError(f"framework.t_connection 缺少 env={ENV} logical_db={LOGICAL_DB} 的配置")

PHYS_DB, HOST, PORT, DB_USER, KEY_VAULT, SECRET, OPTS = _row
JDBC_URL = f"jdbc:mysql://{HOST}:{PORT}/{PHYS_DB}?{OPTS or ''}"
DB_PWD = mssparkutils.credentials.getSecret(KEY_VAULT, SECRET)

def _read(dbtable, **extra):
    r = (spark.read.format("jdbc")
         .option("url", JDBC_URL).option("dbtable", dbtable)
         .option("user", DB_USER).option("password", DB_PWD)
         .option("fetchsize", "10000")
         .option("driver", "com.mysql.cj.jdbc.Driver"))
    for k, v in extra.items():
        r = r.option(k, str(v))
    # MySQL 驱动返回列名保留 DDL 原始大小写；bronze 一律小写，否则漂移审计全是误报
    _df = r.load()
    return _df.toDF(*[c.lower() for c in _df.columns])

def _scalar(sql):
    return _read(f"({sql}) AS q").first()[0]

def _last_watermark():
    """水位来源：优先 framework.control_t_ingestion_state，缺失时回退到目标表 MAX。

    R-5.6 要求以持久化状态为准；但首轮基线跑完状态行才写入，所以必须有回退，
    否则一次状态表被清空就会把整个表重新全量拉一遍。
    """
    try:
        r = spark.sql(f"""
            SELECT last_watermark FROM framework.control_t_ingestion_state
            WHERE lakehouse_schema = '{TARGET_SCHEMA}'
              AND table_name = '{TARGET_TABLE}'
              AND variant = 'new'
        """).first()
        if r is not None and r["last_watermark"] is not None:
            print(f"[watermark] 来自 control_t_ingestion_state: {r['last_watermark']}")
            return r["last_watermark"]
    except Exception as e:
        print(f"[WARN] control_t_ingestion_state 不可读，回退目标表 MAX: {e}")
    v = spark.sql(f"SELECT MAX(`{WATERMARK_COL}`) AS wm FROM {TARGET}").first()["wm"]
    if v is not None:
        print(f"[watermark] 来自目标表 MAX: {v}")
    return v

print(f"[{ENV}] {LOGICAL_DB}.{MYSQL_TABLE} -> {TARGET}  mode={MODE}  batch={_batch_id}")


# ===========================================================================
# 1  水位窗口
# ===========================================================================
last_wm = _last_watermark()
high_wm = _scalar(f"SELECT MAX(`{WATERMARK_COL}`) FROM `{PHYS_DB}`.`{MYSQL_TABLE}`")

if high_wm is None:
    print("源表水位为空，跳过本轮")
    dbutils.notebook.exit("SKIP_EMPTY_SOURCE")

if last_wm is None:
    print("目标表为空 -> 本轮按全量建立基线")
    MODE = "full_overwrite"
else:
    LOW = last_wm - dt.timedelta(seconds=300)   # 回退，防边界并发漏读
    print(f"水位窗口 [{LOW} , {high_wm}]  (回退 300s)")

# ===========================================================================
# 2  读取（窗口内）
# ===========================================================================
_pred = (f"`{WATERMARK_COL}` >= '{LOW.strftime('%Y-%m-%d %H:%M:%S')}' "
         f"AND `{WATERMARK_COL}` <= '{high_wm.strftime('%Y-%m-%d %H:%M:%S')}'") if last_wm else "1=1"
df = _read(f"(SELECT * FROM `{PHYS_DB}`.`{MYSQL_TABLE}` WHERE {_pred}) AS t")


# ===========================================================================
# 3  写入
# ===========================================================================
if SRC_FILTER:
    df = df.filter(SRC_FILTER)
if COL_OVERRIDE:
    for _c, _e in COL_OVERRIDE.items():
        df = df.withColumn(_c, F.expr(_e))

df = (df.withColumn("_ingested_at", F.current_timestamp())
        .withColumn("_batch_id", F.lit(_batch_id)))

# --- 列漂移审计（不阻塞）---
_snapshot = ["id", "source", "transaction_date", "transaction_month", "country_of_residence", "category_type", "category_name", "customer_group", "customer_group_name", "customer_name", "people_soft_customer_id", "pams_customer_id", "galaxy_customer_id", "gst_indicator", "commissionable_ta", "pams_booking_id", "galaxy_order_id", "attraction", "confirmation_commission_no", "bci_no", "pcc_no", "plu", "plu_description", "offer_code", "item_description", "age_group", "invoice_amount_excl_gst", "gst_amount", "invoice_amount_incl_gst", "ticket_validity_start_date", "ticket_quantity", "commission_amount_excl_gst", "commission_gst_amount", "commission_amount_inc_gst", "commission_payment_date", "commission_payment_id", "commission_payment_type", "payment_mode", "payment_amount", "payment_amount_per_ticket", "commission_rate_per_ticket_inc_gst", "commission_type", "commission_speed_type_key", "gst_speed_type_key", "theme_park", "account_book_id", "main_ta_id", "create_time", "update_time", "sub_customer_name", "sub_customer_id", "offer_name", "total_amount_excl_gst", "total_gst_amount", "total_amount_incl_gst", "order_type", "order_status", "offer_quantity", "offer_commission_amount_excl_gst", "offer_commission_gst_amount", "offer_commission_amount_inc_gst", "payment_amount_by_plu", "offer_price", "commission_rate_per_offer_inc_gst", "theme_park_name", "invoice_no", "old_bci_pcc_no", "gst_rate", "relation_no", "order_date"]
_actual = [c for c in df.columns if not c.startswith("_")]
_added = [c for c in _actual if c not in _snapshot]
_lost = [c for c in _snapshot if c not in _actual]
if _added or _lost:
    (spark.createDataFrame([(dt.datetime.now(), TARGET_SCHEMA, TARGET_TABLE, "new",
                             len(_snapshot), len(_actual), ",".join(_added), ",".join(_lost))],
        "run_at timestamp, lakehouse_schema string, table_name string, variant string, "
        "snapshot_cols int, actual_cols int, added_cols string, dropped_cols string")
     .write.mode("append").saveAsTable("framework.audit_bronze_schema_drift"))
    print(f"schema 漂移: +{_added} -{_lost}")

# --- 落表 ---
if MODE == "full_overwrite":
    (df.write.mode("overwrite").option("overwriteSchema", "true").saveAsTable(TARGET))
elif MODE == "append_create_time":
    df.write.mode("append").saveAsTable(TARGET)
elif MODE == "watermark_merge":
    df.createOrReplaceTempView("_src")
    _on = " AND ".join([f"t.`{k}` = s.`{k}`" for k in PRIMARY_KEYS])
    spark.sql(f"""
        MERGE INTO {TARGET} t USING _src s ON {_on}
        WHEN MATCHED THEN UPDATE SET *
        WHEN NOT MATCHED THEN INSERT *
    """)
else:
    raise ValueError(f"unknown MODE={MODE}")

_rows = df.count()
print(f"写入 {TARGET}: {_rows} 行, mode={MODE}")

# 增量 MERGE 删不掉"变成不满足过滤"的行，这里补一刀
if SRC_FILTER and MODE == "watermark_merge":
    _del = f"DELETE FROM {TARGET} WHERE NOT ({SRC_FILTER})"
    spark.sql(_del)
    print(f"过滤清理: {_del[:120]}")


# ===========================================================================
# 4  水位推进（写成功之后才推进；失败不动水位）
# ===========================================================================
_new_wm = (df.agg(F.max(WATERMARK_COL)).first()[0]
           if WATERMARK_COL and MODE in ("watermark_merge", "append_create_time", "full_overwrite")
           else None)

if _new_wm is not None:
    _st = spark.createDataFrame(
        [(TARGET_SCHEMA, TARGET_TABLE, "new", WATERMARK_COL, _new_wm, dt.datetime.now(), "SUCCESS")],
        "lakehouse_schema string, table_name string, variant string, watermark_column string, "
        "last_watermark timestamp, last_run_at timestamp, last_status string")
    _st.createOrReplaceTempView("_st")
    spark.sql("""
        MERGE INTO framework.control_t_ingestion_state t USING _st s
        ON t.lakehouse_schema = s.lakehouse_schema
           AND t.table_name = s.table_name
           AND t.variant = s.variant
        WHEN MATCHED THEN UPDATE SET *
        WHEN NOT MATCHED THEN INSERT *
    """)
    print(f"水位推进 -> {_new_wm}")

# --- 周对账（T2 兜底：不感知物理删除，定期全量比对行数）---
# R-5.8/R-5.9：比对结果必须落审计表，并在漂移时告警（不能只 print）
if RECONCILE and MODE == "watermark_merge":
    _src_rows = _scalar(f"SELECT COUNT(*) FROM `{PHYS_DB}`.`{MYSQL_TABLE}`")
    _tgt_rows = spark.sql(f"SELECT COUNT(*) AS c FROM {TARGET}").first()["c"]
    _delta = _tgt_rows - _src_rows
    _status = "OK" if _delta == 0 else ("LAKE_MORE" if _delta > 0 else "LAKE_LESS")
    print(f"[RECONCILE] 源 {_src_rows} 行 / 湖 {_tgt_rows} 行 / 差 {_delta:+d} -> {_status}")
    (spark.createDataFrame(
        [(ENV, TARGET_SCHEMA, TARGET_TABLE, "new", int(_src_rows), int(_tgt_rows),
          int(_delta), _status, dt.datetime.now())],
        "env string, lakehouse_schema string, table_name string, variant string, "
        "src_rows long, tgt_rows long, delta long, status string, run_at timestamp")
     .write.mode("append").saveAsTable("framework.audit_bronze_reconcile"))
    if _status != "OK":
        _hint = ("湖内偏多：源端可能有物理删除，需全量重校准"
                 if _delta > 0 else "湖内偏少：水位窗口可能漏掉回填/迟到行")
        print(f"  [DRIFT] {_hint}（已写 framework.audit_bronze_reconcile）")

print("DONE", "B037", "dtp_pams_report_report_fixed_commission_support_f_prd")
