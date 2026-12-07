"""重写 old2/README.md：按「只有 bronze 用 edh_raw，silver/gold 用本工程命名」更正。"""
from __future__ import annotations

from pathlib import Path

PROJ = Path(__file__).resolve().parents[2] / "old2"

TEXT = """# old2 —— 复用已有入湖表的报表链路

`old` 的改造版：**入湖层全部去掉**，直接读 `EDH_RAW` 已建好的入湖表，
只保留「更正 → 计算 → 出湖」。

## 命名约定（重要）

| 层 | 命名 | 是否来自 EDH_RAW |
|---|---|---|
| bronze | `<schema>.bronze_raw_<物理库>__<mysql表>` | **是**，直接引用 EDH_RAW 的表 |
| silver | `parms.silver_job_sit_<节点名>` | 否，本工程自己建 |
| gold | `parms.gold_report_bmereport_<表>` | 否，本工程自己建 |
| export | `bmereport.<表>_mf` | 否，写回 MySQL |

只有 bronze 层借用 EDH_RAW 的名字（不建表、只读）；silver 及以上全部沿用本工程命名。

## 与 old 的差别

| 项 | old | old2 |
|---|---|---|
| 入湖 DDL | `01-bronze-ddl/`（38 张） | **已删除** |
| 入湖作业 | `02-bronze-jobs/`（38 个） | **已删除** |
| 入湖 pipeline | `pl_P1_ingest_*`（6 条） | **已删除** |
| 读入湖表 | 本工程自建 | 读 EDH_RAW 的 `<schema>.bronze_raw_*` |
| framework | 5 张表 | 2 张表（`t_connection` / `t_export_mapping`） |
| 编排入口 | 入湖（P1） | **更正层**（`pl_P2_L00_correct`） |
| mapping 行 | 83（bronze 38 + silver 13 + gold 16 + export 16） | 48（silver 16 + gold 16 + export 16） |

## 目录

```
old2/
├─ 01-framework-ddl/   出湖所需的 framework 建表 + 连接种子（2 个文件）
├─ 03-silver-ddl/      62 个（59 + 3 张更正表）
├─ 04-silver-jobs/     34 个（16 个作业 × .sql/.ipynb）
├─ 05-gold-ddl/        17 个
├─ 06-gold-jobs/       11 个（5 个作业）
├─ 07-export-ddl/      19 个
├─ 08-export-jobs/     32 个（16 个作业）
├─ 09-orchestration/   12 条 pipeline + 1 trigger
├─ 10-mapping/         mapping.csv（48 行）+ excluded.csv
└─ contracts/          bronze-replace.json（38 张 bronze 表的 EDH_RAW 实际名）
```

## 入湖表的引用方式

`contracts/bronze-replace.json`：

```json
"bronze_raw_transaction_trans_order": "bme.bronze_raw_bme_transaction_migration_test__trans_order",
"bronze_raw_agent_agent_buyer_created_tax_invoice": "pams.bronze_raw_rwsdb_sit_agent__agent_buyer_created_tax_invoice"
```

SQL 里直接写 EDH_RAW 的实际表名，**不经 `framework.t_table_mapping`**（表名已是物理的，不随环境变）。

## 更正层（原「提升到入湖」的 3 处）

`old` 把 4 处修正下沉到入湖作业。old2 没有入湖作业，改为 silver 更正表 + 作业内 UPDATE/DELETE：

| 作业 | 更正表（本工程命名） | 来源 | 动作 |
|---|---|---|---|
| S031 | `parms.silver_job_sit_correct_trans_order` | 原 S001 第 3 段 / B037 列覆盖 | 6 条 `UPDATE ... SET trans_time` |
| S032 | `parms.silver_job_sit_correct_agent_buyer_created_tax_invoice` | 原 S007 第 1 段 / B004 过滤 | `DELETE WHERE status = 'stop'` |
| S033 | `parms.silver_job_sit_correct_paymt_payment_mpgs_trans_record` | 原 S008 / B022 过滤 | `DELETE WHERE id = 355049` |

结构（幂等，每次整表重建后应用修正）：

```sql
CREATE OR REPLACE TABLE parms.silver_job_sit_correct_xxx USING DELTA AS
SELECT * FROM <EDH_RAW 表>;

UPDATE / DELETE ...;
```

下游已全部改到更正表（`trans_order` 30 处、`buyer_created` 17 处、`mpgs` 8 处）。

> 注：原入湖覆盖表达式里 `'220815001722'` 缺 `BME` 前缀，那条订正永不命中；
> 这里已按基线改为 `'BME220815001722'`。

## 编排

```
pl_pams_daily_master（唯一挂 schedule）
├─ pl_P2_L00_correct    3 个更正作业，串行   ← 入口
├─ pl_P2_L00_compute    S001 / S007
├─ pl_P2_L01 … L08      计算层
└─ pl_P3_export         16 张 _mf
```

16 段 → 11 段（去 6 个入湖，加 1 个更正）。trigger 不变，仍挂 master。

## 部署顺序

```
1. 确认 EDH_RAW 的 38 张入湖表已就绪
2. 建 Lakehouse / Environment（同 old）
3. 导 notebook：20-silver 16 + 30-gold 5 + 40-export 16
4. 跑 INIT_00（schema + t_connection + t_export_mapping + 连接种子）
5. 跑 INIT_01 健康检查
6. 执行 01-framework-ddl / 03-silver-ddl / 05-gold-ddl / 07-export-ddl
7. 执行 07-export-ddl/00-seed-export-mapping.sql（16 行）
8. 导 pipeline，替换 @@NB_*@@ / @@PL_*@@ / @@WORKSPACE_ID@@
9. 建 schedule
```

## 前提

- 入湖数据新鲜度由外部保证；EDH_RAW 的入湖链路必须先跑完
- 更正表整表重建（`CREATE OR REPLACE`），不做 MERGE
- 3 张更正表都在本工程 silver 层，EDH_RAW 里的同名 `silver_corrected_*` **不使用**
"""

(PROJ / "README.md").write_text(TEXT, encoding="utf-8")
print("README.md 已重写")

import re
left = 0
for f in PROJ.rglob("*"):
    if f.is_file() and f.suffix in (".sql", ".ipynb", ".py", ".json", ".csv", ".md"):
        left += len(re.findall(r"silver_corrected_", f.read_text(encoding="utf-8", errors="replace")))
print(f"silver_corrected_ 残留: {left}")