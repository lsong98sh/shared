# output —— DataWorks → Microsoft Fabric 迁移交付

两套工程 + 一套可复用的生成/校验工具。

```
output/
├─ old/        旧 DataWorks（改造前，PSFT 单系统）→ Fabric
├─ new/        新 DataWorks（SAP 并行期，PSFT + SAP 双系统）→ Fabric
└─ toolkit/    生成器、共享契约、规范、MySQL 参考
```

## 两套工程

| | `old/` | `new/` |
|---|---|---|
| 源 | `../prd_dataworks`（SQL 文件） | `../dataworks-new`（.dwma 导出） |
| 作业数 | 71 | 86 |
| 入湖表 | 37 | 50 |
| 中间层作业 | 13 | 20 |
| 报表表 / 作业 | 16 / 5 | 16 / 5 |
| 出湖表 | 16 | 16 |
| pipeline / trigger | 18 / 1 | 17 / 1 |
| SAP 分支 | 无 | **有**（`has_psft` / `has_sap`） |

两套都是同一套命名规则：

```
bronze_raw_<逻辑库>_<mysql表>       silver_job_<DataWorks 节点名>
gold_report_<目标库>_<目标表>        <目标库>.<目标表>_mf
```

## 每个工程里有什么

| 目录 | 内容 | 是 Fabric item 吗 |
|---|---|---|
| `workspace/` | **与 workspace 树一一对应**的部署视图 | ✅ |
| `01-bronze-ddl` `03-silver-ddl` `05-gold-ddl` `07-export-ddl` | 建表 SQL | ❌ DBA 执行 |
| `02-bronze-jobs` `04-silver-jobs` `06-gold-jobs` `08-export-jobs` | `.py` / `.sql` / `.ipynb` 三态 | 只有 `.ipynb` 是 |
| `09-orchestration` | pipeline / trigger / DAG / item-map | pipeline ✅ |
| `10-mapping` `contracts` `_parse` | 唯一事实源与契约 | ❌ |
| `README.md` `00-交付说明.md` `00-复核报告.md` | 文档 | ❌ |

`workspace/` 是从上面这些目录生成的**派生视图**，重建会先清空——不要手改。

## toolkit 里有什么

| 目录 | 内容 |
|---|---|
| `tools/` | 24 个脚本：生成器 6 个、翻译内核 1 个、.dwma 流水线 8 个、校验 9 个 |
| `00-规范/` | 作业规范（90+ 条规则） |
| `contracts/` | 契约：mapping、出湖清单、报表列、源表清单、参考表 |
| `refernces/` | Azure MySQL 8.4 建表包（PAMS / BME），bronze 列类型来源 |
| `templates/` | PyODPS 转换模板（`decode_json`） |
| `_ledger/` | 旧工程的作业账本（100 个作业的基线） |

### 常用命令

在 `output/toolkit/tools/` 下执行：

```powershell
$PY = "<python>"

# 校验
$PY check_project.py ../../old        # DDL 静态校验
$PY check_complete.py ../../old       # 各层文件数对账
$PY verify_new_project.py             # 新工程：悬空表 / 残留 / 编译
$PY check_new_structure.py            # 新工程：括号与结构残留

# 重建部署视图
$PY build_workspace_layout.py ../../old
$PY build_workspace_layout.py ../../new

# 重新生成（以新工程为例）
$PY gen_silver_gold.py new
$PY gen_report_layer.py new
$PY gen_orchestration.py new
$PY gen_bootstrap.py new
```

生成器接受 `old` / `new` 参数（内部叫法 `legacy` / `new`，`sap` 是 `new` 的别名）。

## 新工程的额外一步

`.dwma` 是单文件工程导出，要先解包：

```powershell
$PY parse_dwma.py            # workflow.xml -> _parse/jobs.json + code/*.txt
$PY normalise_codes.py       # 还原 \uXXXX 与转义换行
$PY build_new_contracts.py   # 出湖清单 + 闭包
$PY build_new_mapping.py     # mapping.csv
$PY build_new_export_contracts.py
```

## old → new 切换

先导 old、后导 
ew 时**必须先彻底清掉 old**（item + 湖内全部表 + MySQL _mf）：

- 两套 **65/66 张湖内表同名**，不清会数据混合
- ramework.control_t_ingestion_state 的旧水位会让 new 的入湖作业**静默跳过历史数据**

完整步骤见 [old-to-new 切换说明.md](old-to-new%20切换说明.md)。

## 自证结果

| 检查 | old | new |
|---|---|---|
| `check_project` | 37 张 DDL，0 问题 | 50 张 DDL，0 问题 |
| `check_complete` | all layers complete | all layers complete |
| 悬空表 | 0 | 0 |
| 表名含环境串 | silver 有意带（R-1.4a）；bronze/gold/export 0 | 同左 |
| py 编译 | 59 通过 | 73 通过 |
| 逐作业复核 | 3 轮，收敛到 0 FAIL | 102 项，0 FAIL |

## 不能直接执行

作业依赖 `spark` / `mssparkutils` / `dbutils`，都是 Fabric 运行时注入的，本地 `python x.py` 会 `NameError`。
VSCode 可以做浏览、编辑、diff、代码走查；要执行必须部署到 Fabric。

部署两条路：**Git 集成**（把 `workspace/<WORKSPACE>/<FOLDER>` 提交到仓库后同步）或 **REST API**（按 `_manifest.csv` 批量建 item）。

## 注意

`old` 和 `new` 有同名 item（`pl_pams_daily_master`、`B001__…` 等），Fabric 的 item 名在 workspace 内唯一，
两套必须部署到**不同 workspace**。
