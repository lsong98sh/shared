# task-ms-fabric-legacy

> 旧版 DataWorks（不含 SAP）→ Microsoft Fabric 的完整迁移工程。
> **产物由生成器产出，请勿手改**；规范和生成器在 [`../task-ms-fabric/`](../task-ms-fabric/)。

## 范围

只迁在用的 **9 张报表**（各含 TA 版）：AR Balance Detail、eWallet Balance Detail、
Detailed Transaction、AR Balance Summary、eWallet Balance Summary、Tax Invoice Listing、
Attractions Sales、Fixed Commission、Buyer Created Tax Invoice。

**4 张已弃用报表不迁**：Sales Incentive、Attendance Incentive、Attraction Transaction、Attraction Expired。
裁剪明细见 [`10-mapping/excluded.csv`](10-mapping/excluded.csv)（每行带 `exclude_reason`）。

## 规模

| 项 | 数量 |
|---|---:|
| mapping 行 | 84 |
| 入湖 bronze | 37 张（parms 17 / bme 20） |
| 中间层 silver | 13 个作业 |
| 报表层 gold | 16 张表 |
| 出湖 export | 16 张 `_mf` |
| 作业总数 | 71 |
| notebook | 75 |
| pipeline | 18（P1 6 + P2 10 + P3 1 + master 1） |
| trigger | 1（唯一，挂 master，每天 00:20） |

## 目录

| 目录 | 内容 |
|---|---|
| `00-bootstrap/` | `INIT_00` 建 schema + 连接种子；`INIT_01` 上线前健康检查 |
| `01-bronze-ddl/` | 37 张入湖表 DDL + 建库脚本 + 连接种子 |
| `02-bronze-jobs/` | 37 个入湖作业（`incremental/` 26 + `full/` 11） |
| `03-silver-ddl/` | 中间表 DDL（含 4 张参考表 + `00-seed-reference.sql`） |
| `04-silver-jobs/` | 15 个中间层作业 |
| `05-gold-ddl/` `06-gold-jobs/` | 16 张报表表 + 5 个报表作业 |
| `07-export-ddl/` `08-export-jobs/` | 16 张 `_mf` 表 + 16 个出湖作业 |
| `09-orchestration/` | 18 条 pipeline + 1 个 trigger + DAG + item-map |
| `10-mapping/` | `mapping.csv`（唯一事实源）+ `excluded.csv`（裁剪留档） |

## 先看这三份

1. [`00-交付说明.md`](00-交付说明.md) —— 交付范围、自证结果、参考表怎么灌数
2. [`00-复核报告.md`](00-复核报告.md) —— 逐作业复核发现的问题与修正
3. [`00-完整示例.md`](00-完整示例.md) —— 一条链路走完四层，每层贴真实文件

## 部署顺序

```
1. 传 jar        PAMS_LH_SIT/Files/jars/mysql-connector-j-8.4.0.jar
2. 建 Environment PAMS_ENV_SIT，装驱动，设为 workspace 默认
3. 建 Lakehouse   PAMS_LH_SIT
4. 导 notebook    75 个，每个设 default lakehouse = PAMS_LH_SIT
5. 跑 INIT_00     建 parms/bme/framework + 框架表 + 连接种子
6. 改种子         t_connection 里 host / secret 的 TODO 换真实值
7. 灌参考表       03-silver-ddl/00-seed-reference.sql（4 张，业务方提供数据）
8. 跑 INIT_01     健康检查，有 FAIL 不要往下走
9. 建 DDL         DBA 执行 01 / 05 / 07 三个目录
10. 导 pipeline   18 个，替换 @@WORKSPACE_ID@@ / @@NB_<KEY>@@ / @@PL_<name>@@ / @@ENV@@
11. 建 schedule   trigger 挂 pl_pams_daily_master
```

## 自证

```powershell
$PY="<python>"
$PY ../task-ms-fabric/tools/check_project.py .        # DDL 静态校验
$PY ../task-ms-fabric/tools/check_complete.py .       # 各层文件数与 mapping 对账
$PY ../task-ms-fabric/tools/verify_scope.py           # 悬空表 / 死产出
$PY ../task-ms-fabric/tools/quantify_review.py        # ds 残留计数
```

## 已知边界

- **4 张参考表**（`report_fixed_commission_support` 除外，它是正常入湖）数据由业务方从
  `rws_ods_prd` / `rws_ads_prd` 导出后一次性灌入，不参与每日调度。
- **原 4 个"回写 bronze"的作业已按 JOIN / 非 JOIN 拆分**：
  JOIN 相关的留在 silver（S001 两段、S007 一段），过滤、增删列全部下沉到入湖作业
  （B004 / B022 / B037）。S008 / S009 两个作业删除。详见
  [`03-silver-ddl/00-OVERWRITES-BRONZE.md`](03-silver-ddl/00-OVERWRITES-BRONZE.md)。
- **SAP 变体不在本次交付**，见 [`../task-ms-fabric-sap/README.md`](../task-ms-fabric-sap/README.md)。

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
