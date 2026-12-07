# job-new / python · 4 个 PyODPS 作业

> 生成日期：2026-11-10
> 范围：血缘里 `kind=python` 的全部 **4** 个作业（100 个作业 = 48 入仓 + 22 导出 + 26 SQL + **4 Python**）。
> 权威来源：`task/design-new/job/{改,不改}/`（改动理由、逐行 diff 说明、验证方法都在那边）。本目录只放**可直接发布/对照的脚本本体**。

---

## 1. 清单

| 目录 | 文件 | 行数 | 大小 | 结论 | 为什么 |
|---|---|---|---|---|---|
| [`改/`](改/) | [`check_report_table_data_compare_py.py`](改/check_report_table_data_compare_py.py) | 3711 | 552,170 B | **改** | 报表新增 SAP 行与新列 → 不过滤就每天报不一致 |
| [`改/`](改/) | [`check_report_table_data_compare_smartjoin_py.py`](改/check_report_table_data_compare_smartjoin_py.py) | 1192 | 97,497 B | **改** | SAP 行在 b 侧无对应 → `dw_notfound>0` 每天失败 |
| [`不改/`](不改/) | [`check_sync_status_sub_order_spec.py`](不改/check_sync_status_sub_order_spec.py) | 21 | 645 B | **不改** | 只读行数、不读任何列，与财务/SAP 无关 |
| [`不改/`](不改/) | [`decode_json.py`](不改/decode_json.py) | 134 | 5,948 B | **不改** | 显式取 3 列、无 `select *`、不碰财务列 |

## 2. 命名约定（注意与 design-new 相反）

| 目录 | plain 文件名表示 |
|---|---|
| `task/design-new/job/改/` | `<job>.py` = **原始版**；`<job>（改）.py` = 修改版 |
| **本目录** | **`<job>.py` = 待发布版本**（目录已表明改/不改，故不再加后缀） |

> 与 `job-new/{改,新,不改}/*.json`（DataX 新规格）的约定一致：plain 名 = 要用的那份。

## 3. SAP 改造对它们的影响

### 3.1 必须改的 2 个（本目录 `改/`）

两个脚本都比 `a 侧 = rws_pams_report_prd`（新环境）` vs `b 侧 = rws_ads_prd`（改造前旧快照）`。改造后 a 侧多出 SAP 行 + 新增列：

| 脚本 | 不改的后果 | 改法 |
|---|---|---|
| `check_report_table_data_compare_py` | 行数不等 + 新列 NULL 计数对不上 → **每天报不一致** | a 侧 `SELECT 1 as flag,*` → 16 张报表的**显式原列清单** + `nvl(source_system,'PSFT')='PSFT'` |
| `check_report_table_data_compare_smartjoin_py` | SAP 行在 b 侧找不到对应行 → `dw_notfound>0` → **每天失败** | 同上 |

改动量（外科手术式，只动 16 行 select）：

| 项 | compare_py | smartjoin_py |
|---|---|---|
| 文件行数 | 3,709 → 3,711 | 1,190 → 1,192 |
| 原 `SELECT 1 as flag,*` | 22 段 | 22 段 |
| 改为显式列 + PSFT 过滤 | **16 段**（16 张在范围内的报表） | **16 段** |
| 保留原样 | **6 段**（弃用报表：attendance_incentive ×2、attraction_expired、sales_incentive ×2、attraction_transaction） | 同 |
| 删除行 | 16 行（全部是那 16 条 select，无其它） | 同 |
| `[SAP]` 标注 | 18 处 | 18 处 |

**这两个脚本是 D0「PSFT 零偏差」的验收工具**，不改等于验收手段失效。

### 3.2 明确不受影响的 2 个（本目录 `不改/`）

| 脚本 | 证据 |
|---|---|
| `check_sync_status_sub_order_spec` | 全文只 `iris.count()`，不读任何列；不含 `finance_system`/`source_system`/`sap_`/`book_key` |
| `decode_json` | 显式取 `spec_value`/`order_no`/`sub_order_prod_spec_id` 三列；无 `select *`；读写的表都是 spec/temp 表，不碰 `account_book_flow` 与财务列 |

两者 `grep` 结果：`finance_system`、`source_system`、`sap_`、`book_key`、`has_psft`、`has_sap` **全部 0 次**。

## 4. 部署顺序与前置依赖

```
1. dws ALTER（契约 §13.1）—— 必须先做
2. 报表节点（3.1 / 3.2 / 3.3.1 / 3.3.2 / 3.7）修改版上线
3. 再发布本目录 改/ 下的两个对比脚本
```

原因：脚本里用了 `nvl(source_system, 'PSFT')`，**列不存在会直接报错**。用 `nvl` 而不用 `= 'PSFT'`，是为了兼容「dws 已 ALTER、报表节点还没按新口径跑」的中间态。

若顺序颠倒（先发脚本、后 ALTER），脚本首日执行即失败。

## 5. 验证结果

| 检查 | 结果 |
|---|---|
| `改/` 两个文件与 `design-new/job/改/*（改）.py` **字节一致** | ✅ MD5 相同 |
| `不改/` 两个文件与 `resources/pams/ods/*.json` 的 `nodeContent` 一致 | ✅（仅末尾补换行） |
| 4 个脚本均可编译（`compile()` 通过） | ✅ 4/4 |
| `不改/` 两个脚本不含任何 SAP 相关标识 | ✅ 6 个关键词全部 0 次 |

### MD5（用于检测与 design-new 的漂移）

| 文件 | MD5 |
|---|---|
| `改/check_report_table_data_compare_py.py` | `7787d0ac6cbc53f15559532b65dff356` |
| `改/check_report_table_data_compare_smartjoin_py.py` | `8e0ac3f197a44eae2d21fa8494ae7170` |
| `不改/check_sync_status_sub_order_spec.py` | `562fb565d621f0d3a5787c4201d3de8d` |
| `不改/decode_json.py` | `e771b737f6f41e059db150f13146045a` |

## 6. 注意

- **Python 不生产报表数据**：4 个里 3 个无输出（2 对数 + 1 等待），只有 `decode_json` 产出 2 张 temp 表（喂 `1.1.1` 与弃用报表 `3.5`）。报表的 PSFT/SAP 两套行完全由 SQL 节点产出。
- **SAP 侧的核对不用 Python**：靠新增 SQL 节点 `pams_check_finance_system_set`（issue 3-7/9）、`pams_check_psft_sap_reconcile`（issue 8/11）、`pams_data_monitor_imput_result`（issue 10/12/13）。
- **b 侧是静态旧快照**（`rws_ads_prd`），永远没有 SAP 行 → 这两个对比脚本**只能验 PSFT**，不能验 SAP。这是设计分工，不是缺陷。
- `check_sync_status_sub_order_spec` 在 02:00 轮询、23:00 前必须完成，否则 `RuntimeError`。新增 3 个入仓任务 + 0.1 节点会占用调度窗口，上线后建议观察几天它的完成时间。
