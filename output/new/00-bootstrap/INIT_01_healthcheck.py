# ---------------------------------------------------------------------------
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
    expect = {"parms": 65, "bme": 27, "framework": 3}
    got = {}
    for schema in ("parms", "bme", "framework"):
        got[schema] = spark.sql(f"SHOW TABLES IN {schema}").count()
    miss = {k: (expect.get(k, 0), v) for k, v in got.items() if v < expect.get(k, 0)}
    assert not miss, f"数量不足 {miss}"
    return got
chk("湖内表数量", _tables)

# --- 输出结果表 ---
print(f"\n健康检查 env={ENV}  {dt.datetime.now()}")
for name, status, detail in results:
    flag = "OK  " if status == "PASS" else "FAIL"
    print(f"  [{flag}] {name:18s} {detail}")

_failed = [r for r in results if r[1] == "FAIL"]
if _failed:
    raise RuntimeError(f"{len(_failed)} 项检查未通过，禁止发起调度")
print("\n全部通过，可以发起 pl_pams_daily_master")
