# old → new 切换说明

> 先导入 `old`、后来要导入 `new` 时，**必须把 old 的 item 和数据全部清掉**，包括湖内所有表。
> 本文说明为什么必须清、清什么、按什么顺序清、怎么确认清干净。

---

## 一、为什么必须彻底清

不是洁癖，是四个硬冲突：

### 1. 湖内表 65 / 66 张同名

| | 数量 |
|---|---:|
| old 湖内表 | 66 |
| new 湖内表 | 86 |
| **同名** | **65** |
| old 独有 | 1 |
| new 独有 | 21 |

同一个 Lakehouse、同一个 schema（`parms` / `bme`）、同一批表名。
old 的数据不清，new 的入湖作业会直接 MERGE 进这些表——**两套数据混在一起**，事后无法区分。

### 2. 水位表会"毒化" new

`framework.control_t_ingestion_state` 是按 `(schema, table, variant)` 记水位的。
old 跑过之后，这张表里已经有一批 `last_watermark`。

new 的入湖作业启动时会**先读这个水位**，发现"已经同步过了"，于是只拉很小一段窗口——
**历史数据全部跳过，而且不报错**。这比报错更危险。

### 3. 列集不一致

new 是 SAP 版，报表链路多了 5 个列（`agent_code`、`invoice_fee_amount`、`source_system`、
`commission_invoice_no`、`fliptopup_invoice_no`）。

old 的表还留在那儿时：
- bronze 的 MERGE 会因列集不匹配报错
- gold 的 `CREATE OR REPLACE` 会整表重建（这个没问题），但下游读到的列序可能对不上

### 4. workspace 里 item 同名

`pl_pams_daily_master`、`B001__…`、`INIT_00_…` 两套完全一样。Fabric 的 item 名在 workspace 内唯一，
不清掉 old 就建不了 new。

---

## 二、清理清单

### A. Fabric item（先停调度再删）

| 顺序 | 删什么 | 从哪看 |
|---:|---|---|
| 1 | 停用并删除 trigger `trg_pams_daily_0020` | `90-orchestration/triggers/` |
| 2 | 删 18 条 pipeline（`pl_P1_*` 6 + `pl_P2_*` 10 + `pl_P3_export` + `pl_pams_daily_master`） | `90-orchestration/pipelines/` |
| 3 | 删 73 个 notebook | `old/workspace/…/` 下 5 个目录 |
| 4 | Environment `PAMS_ENV_SIT` 若只服务 old，删 | — |

### B. 湖内数据

在 Lakehouse `PAMS_LH_SIT` 里，逐个 schema 清空：

```sql
-- parms
DROP SCHEMA IF EXISTS parms CASCADE;
-- bme
DROP SCHEMA IF EXISTS bme CASCADE;
-- framework（连接配置 + 水位 + 审计）
DROP SCHEMA IF EXISTS framework CASCADE;
```

> `CASCADE` 会连表一起删。如果 Fabric 的 SQL 端点不支持 `CASCADE`，就先遍历 `SHOW TABLES IN <schema>`
> 逐表 `DROP TABLE`，再 `DROP SCHEMA`。

必须包含 **framework**——`t_connection` 留着问题不大，但 `control_t_ingestion_state` 一定要清，
否则就是第一节说的水位毒化。

### C. MySQL 侧 `_mf` 出湖表

16 张 `bmereportuat.report_*_mf`。

| 为什么必须删 | |
|---|---|
| 新工程的 DDL 用的是 `CREATE TABLE IF NOT EXISTS` | 表已存在就不会按新列集重建 |
| 列集若与 new 不一致 | 出湖 INSERT 会因列数不匹配失败 |
| 即使列集相同 | old 的旧数据会残留，门户读到的可能是旧值 |

```sql
DROP TABLE IF EXISTS bmereportuat.report_attractions_sales_mf;
-- … 16 张，清单见 old/07-export-ddl/ 的文件名
```

### D. 其他

| 项 | 处理 |
|---|---|
| Key Vault 里的 secret | 可复用，不用删 |
| `PAMS_LH_SIT/Files/jars/` 的驱动 | 可复用 |
| old 的 DDL 建的表 | 与 B 重复，随 schema 一起删 |

---

## 三、不能删的

清理范围**只限本工程的命名**。别人的实验对象命名不同，一律不动：

| 类型 | 本工程命名 | 别人的（举例，不要动） |
|---|---|---|
| Notebook | `INIT_*` / `B###__*` / `S###__*` / `G###__*` | 任意 |
| Pipeline | `pl_P1_*` / `pl_P2_*` / `pl_P3_*` / `pl_pams_daily_master` | 任意 |
| Lakehouse | `PAMS_LH_SIT` | 其他湖 |
| Environment | `PAMS_ENV_SIT` | 其他环境 |
| Schema | `parms` / `bme` / `framework` | 其他 schema |

**动手前先确认**：`PAMS_LH_SIT` 里只有本工程的三个 schema 吗？如果别人的实验表也建在
`parms` 里，`DROP SCHEMA parms CASCADE` 会一起删掉——这种情况要先逐表核对，只删 `bronze_raw_*` /
`silver_job_*` / `gold_report_*` / `framework` 三张表。

---

## 四、执行顺序

```
1. 停 schedule（trigger 停用，等正在跑的实例结束）
2. 导出 old 的产出留档（可选）：16 张 _mf 的当前数据
3. 删 trigger → 删 pipeline → 删 notebook
4. DROP SCHEMA parms / bme / framework CASCADE
5. DROP 16 张 MySQL _mf
6. 跑下面的验证 SQL，确认干净
7. 按 new/导入说明.md 导入
```

顺序不能颠倒：先删 item 再删数据。反过来，pipeline 还在跑会往已删的表里写，直接报错刷屏。

---

## 五、怎么确认清干净

在 Fabric notebook 里跑：

```python
for s in ("parms", "bme", "framework"):
    n = spark.sql(f"SHOW TABLES IN {s}").count() if spark.catalog.databaseExists(s) else 0
    print(s, "剩余表:", n)          # 期望 0 或 schema 不存在

print("Lakehouses:", [d for d in spark.catalog.listDatabases()])
```

MySQL 侧：

```sql
SELECT COUNT(*) FROM information_schema.tables
WHERE table_schema = 'bmereportuat' AND table_name LIKE '%\_mf';
-- 期望 0
```

workspace 侧：搜 `B0`、`S0`、`pl_P`、`INIT_`，确认一个都不剩。

---

## 六、如果只是想两套并存

那就**不要**在同一个 workspace / 同一个湖里切换，改成：

| 隔离维度 | old | new |
|---|---|---|
| Workspace | `PAMS-Fabric-Legacy-SIT` | `PAMS-Fabric-Sap-SIT` |
| Lakehouse | `PAMS_LH_LEGACY_SIT` | `PAMS_LH_SAP_SIT` |
| MySQL `_mf` | `report_*_mf`（现状） | 需要另给库或另给表名 |

第三条是硬约束：`_mf` 表名由报表契约决定，两套都写 `bmereportuat.report_*_mf` 就会互相覆盖。
要么分库，要么给 new 的 `_mf` 加后缀（改生成器的 `target_table_mf`）。

在没做这个改造之前，**old 和 new 只能二选一**。
