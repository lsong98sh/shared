# 已知问题登记（Known Issues）

> 记录**已知且已被决策接受**的偏差，避免反复讨论。每条都有归属和处理时机。
> 与 `作业规范.md` §11 待确认的区别：§11 是"还没决定"，这里是"已决定、暂不处理"。

| # | 问题 | 影响范围 | 状态 | 处理时机 | 负责人 |
|---|---|---|---|---|---|
| KI-01 | 报表表 18 个字段精度被压窄 | 4 张报表表 | **已知，暂不处理** | 后续一次性改正 | 待指定 |
| KI-02 | 新增报表表 `_mf` 的类型必须取契约，不能照抄 `bmereportuat` DDL | 22 张 `_mf` | 规避中 | 随 KI-01 一起收敛 | — |

---

## KI-01 · 报表表 18 个字段精度被压窄

**现象**：`bmereport` → `bmereportuat` 迁移时，建表脚本把部分字段的类型压窄了。不是 SAP 改造引起的，是这次库迁移带进来的。

| 表 | 字段 | 旧 | 新 | 后果 |
|---|---|---|---|---|
| `report_attractions_sales`<br>`report_attractions_sales_ta` | `user_role_for_created`<br>`user_role_for_process` | `varchar(1000)` | **`varchar(256)`** | 角色串拼接超 256 直接报错（严格模式下 INSERT 失败） |
| `report_ta_ar_account_balance_summary` | `opening_balance`、`payment`、`utilized_amount`、`closing_balance`、`threshold`、`credit_limit` | `decimal(20,2)` | **`decimal(10,2)`** | 上限 99,999,999.99；账户余额/信用额度超 1 亿即溢出 |
| `report_ta_ewallet_account_balance_summary` | 同上 6 个 | `decimal(20,2)` | **`decimal(10,2)`** | 同上 |
| `report_buyer_created_tax_invoice` | `total_amount_exc_gst`、`total_gst_amount`、`total_amount_inc_amount` | `decimal(20,2)` | **`decimal(10,2)`** | 同上 |

**统计**：22 张报表表中，新增列 0、删除列 0、类型收窄 18 个字段。

**决策**：已知晓，暂不处理，后续一次性改正。

**对本次迁移的约束**：
- 生成的 `_mf` 建表脚本**不得**照抄 `bmereportuat` 的 `decimal(10,2)` / `varchar(256)`，应按 `字段变更清单.md` 的契约取类型。
- 对账阶段若出现溢出/截断报错，先查这条，不是迁移代码的问题。
- 改正时需同步改：`bmereportuat` 真表 → 契约文档 → 本登记表状态置为"已关闭"。

**证据**：`tools/diff_schema.py` 可复算，输出见运行日志；比对源为 `ms_fabric/scripts/Notebook 1.ipynb` 内嵌的旧 `bmereport` 契约与 `references/业务库脚本/BME/*-schema-*.sql`。

---

## KI-02 · `_mf` 建表类型必须以契约为准

**背景**：KI-01 说明"物理 DDL 不等于正确契约"。如果生成器直接读 UAT DDL 产出 `_mf`，会把 18 个错误类型继承下来，等于把 bug 复制到新表。

**规避**：`07-export-ddl` 的生成规则 —— 列名与列序取 UAT DDL（保证与目标库一致），**类型取契约**（`字段变更清单.md` / `export-tables.csv` 的 contract 列）。两者冲突时以契约为准，并在生成日志里打印差异。

**校验**：`check_contract.py` 增加一条 —— 若 `_mf` 某列类型比 UAT DDL 更宽，属预期（KI-01 规避）；若更窄，直接判失败。

---

## 已解决的（保留备查）

| 问题 | 结论 |
|---|---|
| 入湖源表是否被删列 | 否。38 张可比表全部 `ADDITIVE`，共 +42 列，0 删除（`contracts/schema-diff.csv`） |
| `payment/product/transaction` 换库导致 schema 错配 | 已修：schema 按物理库判定（规范 R-1.1），21 张落 `bme` |
| silver/gold 命名带 MySQL 库名 | 已修：silver 不带宽；gold 带**目标库**（规范 R-1.2a/b） |