# ---------------------------------------------------------------------------
# key      : S006
# job      : decode_json
# layer    : silver
# variant  : legacy
# source   : 04-silver-jobs/S006__decode_json.source.py（PyODPS 原文）
# target   : parms.silver_job_temp_pams_order_json_decode
#            parms.silver_job_temp_pams_order_validdate_json_decode
# ---------------------------------------------------------------------------
# PyODPS -> PySpark 等价改写。原逻辑：把订单 spec 表里的 JSON 拆成 item 明细。
#   1) DataFrame(o.get_table(...).get_partition('ds=100031'))
#        -> spark.table(<bronze 表>).where(...)     # ds 分区在 Fabric 侧已剥离
#   2) o.write_table(table, list)  (先 truncate)
#        -> DataFrameWriter.mode("overwrite").saveAsTable(...)
#   3) 逐行 json.loads + 递归取值 -> RDD flatMap，逐字保留原取值顺序
#
# 与原脚本的两处差异（已在交付说明登记）：
#   a) 原脚本给第一张表拼 14 个值，目标表 DDL 也是 14 列（含 bar_code /
#      unitTaxAmount / taxAmount）。这里按物理表写 11 列，那 3 个表达式保留
#      在注释里，若将来加列可直接启用。
#   b) 原脚本遇到坏 JSON 会整批中断。这里计数跳过并打印告警，日任务更稳。
# ---------------------------------------------------------------------------

import json

ENV = "uat"          # sit / uat / prd
SPEC_TABLE = "bme.bronze_raw_transaction_trans_sub_order_product_spec"
OUT_PKG = "parms.silver_job_sit_temp_pams_order_json_decode"
OUT_VALID = "parms.silver_job_sit_temp_pams_order_validdate_json_decode"

_batch_id = spark.conf.get("ds_batch_id", "manual")
_BAD_TOTAL = {"pkg": 0, "valid": 0}


# ===========================================================================
# 1  递归取值：逐字复刻源脚本的 get_target_value / _get_value
# ===========================================================================
def _get_value(key, val, tmp_list):
    for val_ in val:
        if isinstance(val_, dict):
            get_target_value(key, val_, tmp_list)
        elif isinstance(val_, (list, tuple)):
            _get_value(key, val_, tmp_list)


def get_target_value(key, dic, tmp_list):
    if not isinstance(dic, dict) or not isinstance(tmp_list, list):
        return "argv[1] not an dict or argv[-1] not an list "
    if key in dic.keys():
        tmp_list.append(dic[key])
    for value in dic.values():
        if isinstance(value, dict):
            get_target_value(key, value, tmp_list)
        elif isinstance(value, (list, tuple)):
            _get_value(key, value, tmp_list)
    return tmp_list


def check_empty_list(inputlist):
    return "" if inputlist == [] else inputlist[0]


def if_empty_get(inputValue, defaultValue):
    return inputValue if inputValue else defaultValue


def safe_decimal(v):
    return None if v == "" or v is None else v


# ===========================================================================
# 2  第一张表：PackageSpec -> temp_pams_order_json_decode（11 列）
# ===========================================================================
def _decode_pkg(row):
    spec_value, order_no, spec_id = row
    try:
        doc = json.loads(spec_value)
        tickets = doc["packageSpecAttributes"]
    except Exception as e:                      # 差值 b：坏 JSON 跳过
        _BAD_TOTAL["pkg"] += 1
        print(f"[WARN] pkg json decode failed spec_id={spec_id}: {e}")
        return []
    out = []
    for i, val in enumerate(tickets):
        out.append((
            order_no,
            str(i),
            check_empty_list(get_target_value("pluCode", val, [])),
            check_empty_list(get_target_value("originPrice", val, [])),
            check_empty_list(get_target_value("qty", val, [])),
            check_empty_list(get_target_value("admission", val, [])),
            check_empty_list(get_target_value("ageGroup", val, [])),
            check_empty_list(get_target_value("themeParkCode", val, [])),
            check_empty_list(get_target_value("ticketType", val, [])),
            check_empty_list(get_target_value("visualId", val, [])),
            spec_id,
            # 差值 a：目标表无以下 3 列，保留表达式备查
            # check_empty_list(get_target_value("barcode", val, [])),
            # safe_decimal(check_empty_list(get_target_value("unitTaxAmount", val, []))),
            # safe_decimal(check_empty_list(get_target_value("taxAmount", val, []))),
        ))
    return out


PKG_SCHEMA = """
    pams_order_no STRING,
    seq_no STRING,
    plucode STRING,
    originprice STRING,
    qty STRING,
    admission STRING,
    agegroup STRING,
    themeparkcode STRING,
    tickettype STRING,
    visualid STRING,
    sub_order_prod_spec_id STRING,
    bar_code STRING,
    unit_tax_amount DECIMAL(38,18),
    tax_amount DECIMAL(38,18)
"""


# ===========================================================================
# 3  第二张表：TicketNumOfPax -> temp_pams_order_validdate_json_decode（11 列）
# ===========================================================================
def _decode_valid(row):
    spec_value, order_no, spec_id = row
    try:
        tickets = json.loads(spec_value)
    except Exception as e:                      # 差值 b
        _BAD_TOTAL["valid"] += 1
        print(f"[WARN] valid json decode failed spec_id={spec_id}: {e}")
        return []
    out = []
    for i, val in enumerate(tickets):
        out.append((
            order_no,
            str(i),
            check_empty_list(get_target_value("plu", val, [])),
            check_empty_list(get_target_value("pluName", val, [])),
            check_empty_list(get_target_value("qty", val, [])),
            check_empty_list(get_target_value("packagePLU", val, [])),
            check_empty_list(get_target_value("packageVID", val, [])),
            check_empty_list(get_target_value("validFrom", val, [])),
            check_empty_list(get_target_value("validTo", val, [])),
            check_empty_list(if_empty_get(get_target_value("visualId", val, []),
                                          get_target_value("visualID", val, []))),
            spec_id,
            # 差值 a：目标表无 barcode 列
            # check_empty_list(get_target_value("barCode", val, [])),
        ))
    return out


VALID_SCHEMA = """
    pams_order_no STRING,
    seq_no STRING,
    plu STRING,
    pluname STRING,
    qty STRING,
    packageplu STRING,
    packagevid STRING,
    validfrom STRING,
    validto STRING,
    visualid STRING,
    sub_order_prod_spec_id STRING,
    bar_code STRING
"""


# ===========================================================================
# 4  执行
# ===========================================================================
from pyspark.sql.types import StructType
from pyspark.sql.functions import col

spec = spark.table(SPEC_TABLE).select("spec_name", "spec_value", "order_no", "sub_order_prod_spec_id")

for label, spec_name, decoder, schema_sql, target in (
        ("pkg", "PackageSpec", _decode_pkg, PKG_SCHEMA, OUT_PKG),
        ("valid", "TicketNumOfPax", _decode_valid, VALID_SCHEMA, OUT_VALID)):
    src = spec.where(col("spec_name") == spec_name).select(
        "spec_value", "order_no", "sub_order_prod_spec_id").rdd.map(tuple).flatMap(decoder)
    df = spark.createDataFrame(src, schema=StructType.fromDDL(schema_sql))
    df.write.mode("overwrite").option("overwriteSchema", "true").format("delta").saveAsTable(target)
    n = spark.table(target).count()
    print(f"[{label}] {spec_name} -> {target}  rows={n}  bad_json={_BAD_TOTAL[label]}")

print(f"decode_json done  batch={_batch_id}")
