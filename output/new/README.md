# dataworks-new-msfabric

> SAP 版 DataWorks（`dataworks-new`，`.dwma` 工程导出）→ Microsoft Fabric 的迁移工程。
> 产物由生成器产出，**请勿手改**；规范见 [`00-规范/作业规范.md`](00-规范/作业规范.md)，源头在 `../task-ms-fabric/`。

## 源与范围

| 项 | 值 |
|---|---|
| 源 | `../dataworks-new`（`.dwma`，`src/workflows/BUSINESS_PAMS/workflow.xml`） |
| 源节点 | 108（ODPS_SQL 29 / DI 75 / PYODPS3 4） |
| 数据源 | PAMS_AGENT / USER / PAYMENT / PRODUCT / TRANSACTION / REPORT |
| 迁移范围 | **86 个作业**：50 入库 + 19 SQL + 1 PyODPS + 16 出湖 |
| 不迁 | 4 张弃用报表的 6 个出湖 + 其上游，以及校验/监控类作业 |

弃用报表：Sales Incentive、Attendance Incentive、Attraction Transaction、Attraction Expired。
保留 9 张在用报表（各含 TA 版）：AR/eWallet Balance Detail、AR/eWallet Balance Summary、
Detailed Transaction、Tax Invoice Listing、Attractions Sales、Fixed Commission、Buyer Created Tax Invoice。

## 规模

| 项 | 数量 |
|---|---:|
| mapping 行 | 102（bronze 50 / silver 20 / gold 16 / export 16） |
| 入湖表 | 50（parms 23 / bme 27） |
| 中间层作业 | 20（19 SQL + 1 PyODPS） |
| 中间表 DDL | 72 |
| 报表表 | 16 |
| 出湖表 | 16 |
| 作业总数 | 86 |
| pipeline | 17（P1 6 + P2 9 + P3 1 + master 1） |
| trigger | 1（挂 master） |

## 目录

| 目录 | 内容 |
|---|---|
| `_parse/` | `.dwma` 解包结果：`jobs.json` + `code/<作业名>.txt` |
| `contracts/` | 本次迁移的契约：出湖清单、报表列契约、入库清单、参考表 |
| `00-bootstrap/` | `INIT_00` 建 schema + 连接种子；`INIT_01` 健康检查 |
| `01-bronze-ddl/` `02-bronze-jobs/` | 50 张入湖表 + 50 个入湖作业 |
| `03-silver-ddl/` `04-silver-jobs/` | 中间表 + 20 个作业（含 SAP 双系统分支） |
| `05-gold-ddl/` `06-gold-jobs/` | 16 张报表表 + 5 个报表作业 |
| `07-export-ddl/` `08-export-jobs/` | 16 张 `_mf` + 16 个出湖作业 |
| `09-orchestration/` | 17 条 pipeline + 1 trigger + DAG + item-map |
| `10-mapping/` | `mapping.csv`（唯一事实源） |

## 命名规则

| 层 | 规则 | 示例 |
|---|---|---|
| bronze | `bronze_raw_<逻辑库>_<mysql表>` | `parms.bronze_raw_agent_account_book` |
| silver | `silver_job_<DataWorks 节点名>` | `parms.silver_job_pams_generate_finance_system_set` |
| gold | `gold_report_<目标库>_<目标表>` | `parms.gold_report_bmereportuat_report_fixed_commission` |
| export | `<目标库>.<目标表>_mf` | `bmereportuat.report_fixed_commission_mf` |

bronze / gold / 出湖表名不含环境串，物理库在运行期由 `framework.t_connection` 解析；
silver 中间层按 R-1.4a 带环境段（`silver_job_sit_*`），便于同湖多环境时按前缀清理。

## 与旧工程（legacy）的差异

| 项 | legacy | 本项目 |
|---|---|---|
| 源形态 | 纯 SQL 文件目录 | `.dwma` 单 workflow.xml |
| 作业数 | 71 | 86 |
| 入湖表 | 37 | 50 |
| SAP 分支 | 无 | **有**（`has_psft` / `has_sap`，新增 5 列） |
| 新增节点 | — | `pams_generate_finance_system_set`（路由节点，5 个报表依赖） |

## 部署顺序

```
1. 传 jar        PAMS_LH_SIT/Files/jars/mysql-connector-j-8.4.0.jar
2. 建 Environment PAMS_ENV_SIT，装驱动，设为 workspace 默认
3. 建 Lakehouse   PAMS_LH_SIT
4. 导 notebook    91 个 + 4 个 bootstrap，每个设 default lakehouse
5. 跑 INIT_00     建 parms/bme/framework + 框架表 + 连接种子
6. 改种子         t_connection 里 host / secret 的 TODO 换真实值
7. 灌参考表       contracts/reference-tables.json 列出的表
8. 跑 INIT_01     健康检查，有 FAIL 不要往下走
9. 建 DDL         DBA 执行 01 / 05 / 07 三个目录
10. 导 pipeline   17 个，替换 @@WORKSPACE_ID@@ / @@NB_<KEY>@@ / @@PL_<name>@@ / @@ENV@@
11. 建 schedule   trigger 挂 pl_pams_daily_master
```

## 文档

- [`SAP版迁移方案.docx`](SAP版迁移方案.docx) —— 范围、命名、规模、三阶段编排、SAP 改造、已知差异
- [`SAP版迁移方案-明细表.xlsx`](SAP版迁移方案-明细表.xlsx) —— 出湖表 / 入湖表 / mapping / 报表列契约 / 闭包 / 不迁清单（6 个 sheet）
- [`00-交付说明.md`](00-交付说明.md) —— 自证结果与已知差异

## 自证

```powershell
$PY = "<python>"
$PY ../task-ms-fabric/tools/check_project.py .        # DDL 静态校验
$PY ../task-ms-fabric/tools/check_complete.py .       # 各层文件数与 mapping 对账
$PY ../task-ms-fabric/tools/verify_new_project.py     # 悬空表 / 残留 / 编译
```

当前结果：`check_project` 50 张 DDL 0 问题、`check_complete` 各层完整、
悬空表 0、DataWorks 变量 0、`PARTITIONED BY` 0、项目前缀 0、68 个 py 编译通过、91 个 notebook 合法。

## 已知差异（待确认）

1. **报表列类型为推断值**：新工程的报表契约从 MaxCompute DDL 反推（STRING→varchar、DOUBLE→double），
   没有 UAT MySQL DDL 对照，上线前需按 `known-issues KI-01` 复核。
2. **`${bizdate}` 已去掉**：DataWorks 的调度变量在 Fabric 侧不存在，含该变量的临时表名变成静态名，
   每天覆盖写。
3. **出湖 `postSql` 里的 `${bizdate}` 改成 `{BIZDATE}` 占位**，需要在出湖作业里由 notebook 参数提供。

## 导入 Fabric / 用 VSCode 打开

`workspace/` 目录是与 Fabric workspace **一一对应**的视图：

```
workspace/
└─ EDH-NG-SIT-BT/                 ← workspace 名
   └─ PAMS_REPORT_SIT/            ← 工程文件夹
      ├─ 00-bootstrap/     2  notebook
      ├─ 10-bronze/       50
      ├─ 20-silver/       20
      ├─ 30-gold/          5
      ├─ 40-export/       16
      ├─ 90-orchestration/ 17 pipeline + 1 trigger
      └─ _manifest.csv     导入清单
```

每个 notebook 的 `default_lakehouse_name` 已填为 `PAMS_LH_SIT`（可用 `MSF_LAKEHOUSE` 覆盖后重生成）。

**VSCode 能做什么**：打开、浏览、编辑、diff、代码走查。

**VSCode 不能直接执行**：脚本依赖 `spark` / `mssparkutils` / `dbutils`（Fabric 运行时注入），
本地 `python x.py` 会 `NameError`。要跑通需要补 `mssparkutils` 替身 + 本地 PySpark + 测试连接配置，
且仍无法验证 Delta 写入、湖表解析、pipeline 编排等 Fabric 特有行为。

**部署两条路**：
1. **Git 集成**（推荐）：把 `workspace/EDH-NG-SIT-BT/PAMS_REPORT_SIT` 提交到仓库，
   Fabric workspace 连 Azure DevOps / GitHub 同步成 item。
2. **REST API**：按 `_manifest.csv` 批量创建 item，再回填真实 id。

注意：`EDH-NG-SIT-BT` 里只能放**一个**变体。legacy 与 SAP 两版同名 item（如 `pl_pams_daily_master`），
必须部署到不同 workspace（规范 R-1.19）。
