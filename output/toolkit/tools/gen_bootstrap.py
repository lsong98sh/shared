"""Generate 00-bootstrap: schema+seed initialiser and a health check notebook."""
from __future__ import annotations

import csv
import json
import sys
import re
from pathlib import Path

HERE = Path(__file__).resolve()
ROOT = HERE.parents[2]
_W = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1] in ("legacy", "sap", "new") else "legacy"
PROJ = (ROOT / "old" if _W == "sap"
        else ROOT / "new" if _W == "new"
        else ROOT / "old")
DDL = PROJ / "01-bronze-ddl"
OUT = PROJ / "00-bootstrap"

INIT_SQL = '''# ---------------------------------------------------------------------------
# INIT_00 · 建 schema + 灌连接配置 + 建框架表
# 一次性执行；幂等（CREATE IF NOT EXISTS + 先删后插）
# ---------------------------------------------------------------------------
# 由 tools/gen_bootstrap.py 生成。前置：已把 PAMS_LH_SIT 设为本 notebook 的默认湖。
# ---------------------------------------------------------------------------

import re

ENV = "sit"          # 目前只有 sit

def run_script(spark, text):
    """按顶层分号切句并逐条执行（跳过注释行）。"""
    text = "\\n".join(l for l in text.splitlines() if not l.strip().startswith("--"))
    buf, quote, done = [], None, []
    for ch in text:
        if quote:
            buf.append(ch)
            if ch == quote:
                quote = None
            continue
        if ch in "'\\"":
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
@@SCHEMA_SQL@@
"""

SEED_SQL = r"""
@@SEED_SQL@@
"""

print(f"[bootstrap] env={ENV}")
run_script(spark, CREATE_SCHEMA_SQL)
print("  schema + 框架表就绪")

_run_seed = re.sub(r"'sit'", f"'{ENV}'", SEED_SQL)
run_script(spark, _run_seed)
print("  连接配置已灌入（host / secret 仍是 TODO，需按环境替换）")

print(spark.sql("SELECT env, logical_db, physical_db FROM framework.t_connection ORDER BY env, logical_db").show(50, False))
'''

INIT_CHECK = '''# ---------------------------------------------------------------------------
# INIT_01 · 上线前健康检查
# 逐项验证：连接配置 / Key Vault 取密 / MySQL 可达 / 湖内表数量
# 任何一项 FAIL 就不要发起正式调度
# ---------------------------------------------------------------------------
# 由 tools/gen_bootstrap.py 生成。

ENV = "sit"

import datetime as dt

results = []
def chk(name, fn):
    try:
        detail = fn()
        results.append((name, "PASS", str(detail)))
    except Exception as e:
        results.append((name, "FAIL", f"{type(e).__name__}: {e}"))

# --- 1 连接配置齐不齐（每环境应为 6 条：5 个源库 + report）---
def _conn_count():
    n = spark.sql(f"SELECT COUNT(*) c FROM framework.t_connection WHERE env='{ENV}' AND is_enabled").first()["c"]
    assert n == 6, f"期望 6 行，实际 {n}"
    return f"{n} 行"
chk("t_connection 配置", _conn_count)

# --- 2 Key Vault 能取到密码 ---
def _secret():
    r = spark.sql(f"SELECT key_vault, secret_name FROM framework.t_connection WHERE env='{ENV}' LIMIT 1").first()
    s = mssparkutils.credentials.getSecret(r["key_vault"], r["secret_name"])
    assert s, "取到空值"
    return f"{r['key_vault']}/{r['secret_name']} len={len(s)}"
chk("Key Vault 取密", _secret)

# --- 3 每个逻辑库都能连上 MySQL ---
def _connect_all():
    rows = spark.sql(f"SELECT * FROM framework.t_connection WHERE env='{ENV}' AND is_enabled").collect()
    bad = []
    for r in rows:
        try:
            pwd = mssparkutils.credentials.getSecret(r["key_vault"], r["secret_name"])
            url = f"jdbc:mysql://{r['host']}:{r['port']}/{r['physical_db']}?{r['jdbc_options'] or ''}"
            (spark.read.format("jdbc").option("url", url)
                  .option("dbtable", "(SELECT 1 AS ok) q")
                  .option("user", r["user_name"]).option("password", pwd)
                  .option("driver", "com.mysql.cj.jdbc.Driver").load())
        except Exception as e:
            bad.append(f"{r['logical_db']}: {str(e)[:60]}")
    assert not bad, "; ".join(bad)
    return f"{len(rows)} 个库全部可达"
chk("MySQL 连通性", _connect_all)

# --- 4 湖内表数量对账 ---
def _tables():
    expect = @@EXPECT@@
    got = {}
    for schema in ("parms", "bme", "framework"):
        got[schema] = spark.sql(f"SHOW TABLES IN {schema}").count()
    miss = {k: (expect.get(k, 0), v) for k, v in got.items() if v < expect.get(k, 0)}
    assert not miss, f"数量不足 {miss}"
    return got
chk("湖内表数量", _tables)

# --- 输出结果表 ---
print(f"\\n健康检查 env={ENV}  {dt.datetime.now()}")
for name, status, detail in results:
    flag = "OK  " if status == "PASS" else "FAIL"
    print(f"  [{flag}] {name:18s} {detail}")

_failed = [r for r in results if r[1] == "FAIL"]
if _failed:
    raise RuntimeError(f"{len(_failed)} 项检查未通过，禁止发起调度")
print("\\n全部通过，可以发起 pl_pams_daily_master")
'''


def cell(src: str) -> dict:
    return {"cell_type": "code", "metadata": {}, "source": src.splitlines(keepends=True),
            "outputs": [], "execution_count": None}


def notebook(md: str, code: str) -> str:
    nb = {"cells": [
        {"cell_type": "markdown", "metadata": {}, "source": md.splitlines(keepends=True)},
        cell(code)],
        "metadata": {"kernelspec": {"display_name": "Synapse PySpark", "name": "synapse_pyspark",
                                    "language": "Python"},
                     "language_info": {"name": "python"},
                     "dependencies": {"lakehouse": {"default_lakehouse_name": "PAMS_LH_SIT",
                                                    "default_lakehouse_workspace_id": ""}}},
        "nbformat": 4, "nbformat_minor": 5}
    return json.dumps(nb, ensure_ascii=False, indent=1)


def main() -> None:
    OUT.mkdir(exist_ok=True)
    schema_sql = (DDL / "00-create-schema.sql").read_text(encoding="utf-8")
    seed_sql = (DDL / "01-seed-connection.sql").read_text(encoding="utf-8")

    init = (INIT_SQL
            .replace("@@SCHEMA_SQL@@", schema_sql.strip())
            .replace("@@SEED_SQL@@", seed_sql.strip()))
    (OUT / "INIT_00_create_schema_and_seed.py").write_text(init, encoding="utf-8")
    (OUT / "INIT_00_create_schema_and_seed.ipynb").write_text(
        notebook("# INIT_00 · 建 schema + 灌连接配置\n\n一次性执行，幂等。", init), encoding="utf-8")

    _mp = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    _cnt: dict[str, int] = {}
    for _r in _mp:
        if _r["layer"] in ("bronze", "silver", "gold"):
            _cnt[_r["lakehouse_schema"]] = _cnt.get(_r["lakehouse_schema"], 0) + 1
    _ref = json.loads((ROOT / "toolkit/contracts/reference-tables.json").read_text(encoding="utf-8"))
    _cnt["parms"] = _cnt.get("parms", 0) + len(_ref["tables"])
    _cnt["framework"] = 3
    expect = _cnt
    chk = INIT_CHECK.replace("@@EXPECT@@", json.dumps(expect))
    (OUT / "INIT_01_healthcheck.py").write_text(chk, encoding="utf-8")
    (OUT / "INIT_01_healthcheck.ipynb").write_text(
        notebook("# INIT_01 · 上线前健康检查\n\n连接 / 密钥 / 连通性 / 表数量，任何 FAIL 都不要发起调度。", chk),
        encoding="utf-8")

    print("00-bootstrap: 2 notebooks x2 files")
    print("  期望表数:", expect)


if __name__ == "__main__":
    main()