# toolkit —— 工具说明

生成器、翻译内核、校验脚本，以及它们依赖的共享资源。

```
toolkit/
├─ tools/        25 个脚本
├─ 00-规范/      作业规范（90+ 条规则，所有生成器的依据）
├─ contracts/    契约：mapping、出湖清单、报表列、源表清单、参考表
├─ refernces/    Azure MySQL 8.4 建表包（PAMS / BME），bronze 列类型来源
├─ templates/    PyODPS 转换模板（decode_json）
├─ _ledger/      作业账本（100 个作业的基线路径、上下游、cron）
└─ _baseline/    基线源码：job-new 79 个 DataX 规格 + prd_dataworks 30 个 SQL
```

工具靠目录层级定位：`tools/x.py` → `parents[1] = toolkit`、`parents[2] = output`。
所以**不要移动 tools/ 的位置**，否则路径全断。

---

## 一、生成器（6 个）

按顺序跑，前一个的输出是后一个的输入。

| 脚本 | 产物 | 说明 |
|---|---|---|
| `gen_bronze_ddl.py` | `01-bronze-ddl/` | 50/37 张入湖表 DDL。列类型从 `refernces/` 的 MySQL 建表包解析，附 PK / 水位列 / 增量策略 |
| `gen_bronze_jobs.py` | `02-bronze-jobs/` | 每个入湖作业一个 notebook：JDBC 读、水位窗口、MERGE、框架列、漂移审计 |
| `gen_silver_gold.py` | `04-silver-jobs/` `06-gold-jobs/` | 把 DataWorks SQL 翻译成 Spark SQL；`sqltranslate.py` 是内核 |
| `gen_report_layer.py` | `03-silver-ddl/` `05-gold-ddl/` `07-export-ddl/` `08-export-jobs/` | 报表表 DDL、`_mf` 出湖 DDL、JDBC 写入作业、参考表建表 + seed |
| `gen_orchestration.py` | `09-orchestration/` | 按血缘分层，出 3 阶段 pipeline + 单 trigger + DAG + item-map |
| `gen_bootstrap.py` | `00-bootstrap/` | INIT_00（建 schema + 连接种子）、INIT_01（健康检查） |

```powershell
$PY gen_bronze_ddl.py
$PY gen_bronze_jobs.py new        # old | new
$PY gen_silver_gold.py new
$PY gen_report_layer.py new
$PY gen_orchestration.py new
$PY gen_bootstrap.py new
```

`gen_bronze_ddl.py` 一次处理两个工程；其余接 `old` / `new`（`sap` 是 `new` 的别名）。

---

## 二、翻译内核（1 个）

| 脚本 | 说明 |
|---|---|
| `sqltranslate.py` | MaxCompute → Spark SQL。处理 `ds` 分区剥离、`\|`\| 转 `concat`、`decode`/`nvl`/`wm_concat` 改写、`decimal` 精度、`ds='100031'` 残留清理 |

不改这个文件就能支持新语法；改了要同时验证两个工程。

已知的坑（都踩过）：

- `\|`\| 的操作数扫描要把 `CASE … END` 当一个整体，否则产出 `concat(case) when …` 这种不可解析的 SQL
- `ds` 剥离不能吃掉换行，否则 `gst_rate, ds\nfrom` 会粘成 `gst_ratefrom`
- 删 `, a.ds` 时要保留尾部空白

---

## 三、新工程（.dwma）专用流水线（8 个）

新工程的源是单个 `workflow.xml`，要先解包再建契约。

| 脚本 | 做什么 |
|---|---|
| `parse_dwma.py` | 解 `workflow.xml` → `_parse/jobs.json` + `_parse/code/<作业名>.txt`；识别 DI 方向（ingest/export）、读写表、列清单 |
| `normalise_codes.py` | 还原 CDATA 里的 `\uXXXX` 和转义换行 |
| `build_new_contracts.py` | 反向闭包：从 16 个出湖作业回溯到 50 个入湖作业；产出 `exports.csv` / `ingest.csv` / `closure.json` |
| `build_new_mapping.py` | 生成 `10-mapping/mapping.csv`（102 行）；gold 行按 SQL 文本里的写入目标反查产出节点 |
| `build_new_export_contracts.py` | 出湖契约：`export-tables.csv` + `report-contract.json`（列序取自 DataX writer） |
| `build_new_docs.py` | Word 方案 + Excel 明细表（6 sheet） |
| `build_workspace_layout.py` | 生成 `workspace/` 部署视图，并把 notebook 的 `default_lakehouse_name` 填好 |
| `build_new_review_inventory.py` | 逐作业复核清单（102 项，带文件列表） |

```powershell
$PY parse_dwma.py
$PY normalise_codes.py
$PY build_new_contracts.py
$PY build_new_mapping.py
$PY build_new_export_contracts.py
$PY gen_bronze_ddl.py
$PY gen_bronze_jobs.py new
$PY gen_silver_gold.py new
$PY gen_report_layer.py new
$PY gen_orchestration.py new
$PY gen_bootstrap.py new
$PY build_workspace_layout.py ../../new
$PY build_new_docs.py
```

---

## 四、校验（10 个）

分两类：**静态校验**（读产物文本）和**自证汇总**。

| 脚本 | 查什么 | 用在哪 |
|---|---|---|
| `check_project.py <proj>` | DDL 表名/列数/框架列/反引号；无主键表是否有"禁止 MERGE"提示 | 两个工程 |
| `check_complete.py <proj>` | 各层文件数与 mapping 对账、JSON 合法性、出湖表是否都带 `_mf` | 两个工程 |
| `verify_new_project.py` | 悬空表、表名含环境串、py 编译、notebook JSON、残留汇总 | 新工程 |
| `check_new_structure.py` | 括号平衡、`collect_list` 双参、空 `case when`、连续逗号 | 新工程 |
| `check_expr_corruption.py` | 单参 `nullif/replace/regexp_replace`、`concat` 首参是 `end`、`where` 丢失 | 两个工程 |
| `check_review2.py` | `{{c}}`、`ON AND`、单参 `coalesce`、`@@` 占位、项目前缀 | 两个工程 |
| `check_100031.py` | `'100031'` 是否只剩注释里 | 两个工程 |
| `quantify_new_leftovers.py` | `${var}`、`PARTITIONED BY`、`ds` 残留计数 | 新工程 |
| `final_verify.py` | 一次跑完两个工程：计数、命名、编译、JSON | 两工程汇总 |

```powershell
$PY check_project.py old
$PY check_complete.py old
$PY check_project.py new
$PY check_complete.py new
$PY verify_new_project.py
$PY final_verify.py
```

**判定标准**：所有 `[BAD]` / 非零计数都必须为 0 才算通过。

---

## 五、共享资源

| 目录 | 谁在用 |
|---|---|
| `00-规范/作业规范.md` | 所有生成器的规则来源；改规则先改这里 |
| `contracts/mapping.csv` | 唯一事实源：每个作业的层、目标表、主键、水位、策略 |
| `contracts/source-tables.csv` | 794 张源表的主键/水位/时间列判定结果 |
| `refernces/业务库脚本/` | bronze 列类型与注释的唯一来源 |
| `_ledger/tasks.json` | 旧工程的作业账本：基线路径、上下游、cron |
| `_baseline/` | 基线源码，`_ledger` 里的路径指向这里 |

---

## 六、常见操作

**改一张表的命名**：改 `contracts/mapping.csv`（或新工程的 `10-mapping/mapping.csv`），再跑对应生成器。

**加一条翻译规则**：改 `sqltranslate.py`，跑两个工程的 `gen_silver_gold.py`，再跑全部校验——任何一条 `[BAD]` 不为 0 都不能提交。

**重建部署视图**：`build_workspace_layout.py ../../old`（或 `../../new`）。会清空 `workspace/` 再重建，**不要手改 `workspace/` 里的东西**。

**换环境**：`build_workspace_layout.py` 支持环境变量覆盖：

```powershell
$env:MSF_ENV="UAT"; $env:MSF_LAKEHOUSE="PAMS_LH_UAT"; $env:MSF_WORKSPACE="EDH-NG-UAT-BT"
$PY build_workspace_layout.py ../../new
```

---

## 七、不要做的事

- 不要移动 `tools/` 的位置（目录层级是路径解析的依据）
- 不要手改 `workspace/`、`01-*-ddl`、`02-*` 等生成物——会被下次生成覆盖
- 不要只改一个工程就提交翻译规则——两个工程共用 `sqltranslate.py`
- 不要跳过 `check_complete.py`：它抓过"gold 挂到出湖作业上"这类结构错误

---

## 八、部署脚本 `deploy_fabric.py`

把 `workspace/` 里的 item 批量创建到 Fabric workspace。**只创建，不删除、不覆盖。**

```powershell
$PY = "<python>"
$WS = "<workspace GUID>"
$TOKEN = az account get-access-token --resource https://api.fabric.microsoft.com --query accessToken -o tsv

# 1) 离线体检：item 数、批内重名、占位符分布（不发请求）
$PY deploy_fabric.py plan --project ../../new

# 2) 建 notebook，并把返回的 id 回填到 item-map.csv
$PY deploy_fabric.py notebooks --project ../../new --workspace $WS --token $TOKEN

# 3) 建 pipeline（先建主控，再建引用它的 master）
$PY deploy_fabric.py pipelines --project ../../new --workspace $WS --token $TOKEN
```

### 行为约定

| 项 | 做法 |
|---|---|
| 创建前查重 | 先 `GET /items?type=...` 列现有 item，同名 → 记 `CONFLICT` 跳过 |
| 长任务 | `202 + Location` 轮询到 `Succeeded` |
| 回填 id | notebook 创建成功后写 `09-orchestration/manifests/item-map.csv` 的 `notebook_id` |
| pipeline 顺序 | 引用 `@@PL_*@@` 的（master）在后者，最多重试 3 轮 |
| 失败 | 打印 HTTP 码和原始响应，不中断其余 item |

### 脚本**不**做的事

| 项 | 原因 / 替代 |
|---|---|
| 建 Lakehouse / Environment | 数量少，手工建更快；Environment 装库还要走 Libraries 上传 |
| 执行 DDL | 需要 DBA 按 `01/05/07-*-ddl` 执行 |
| 灌参考表 | 数据要业务方提供 |
| 配日程 | **Fabric 的 schedule 不是独立 item**，在 pipeline 的 Schedule 页签里配（每天 00:20，Asia/Singapore） |
| 删除 / 覆盖已有 item | 明确不做——别人的实验对象必须保留 |

### 未验证的部分

脚本的 `plan` 模式在本地跑通了（new 110 个 item、old 91 个），但 **POST 创建没有在你的租户上验证过**：

- `Create Item with Definition` 是否对你的容量开放，取决于 Fabric 版本
- 报错会原样打印（HTTP 码 + 响应体），按提示调 `part_name` 或 API 版本即可
