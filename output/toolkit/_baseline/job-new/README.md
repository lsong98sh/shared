# job-new · DataX 任务的新规格 JSON（全量 73 个）

> 生成日期：2026-11-10
> 作用：把仓库里 **旧规格** 的 DataX task JSON 全部转成 **DataWorks 控制台/新版数据集成的新规格**（`type/version/steps`），按 `改 / 新 / 不改` 分三个目录。
> 规格基准：用户提供的控制台样本（`dtp_pams_agent_agent_fliptopup_fee_commodity_f`）—— 本目录同名文件与之**逐字段结构相等**（已验证 `dict ==` 为 True）。

---

## 1. 目录与数量

| 目录 | 数量 | 含义 | 列清单来源 |
|---|---|---|---|
| [`改/`](改/) | **21** | 本次要改的 DataX 任务（16 导出 + 1 bkp 回抽 + 4 入仓） | `design-new/job/改/<job>（改）.json`（**已含新增列**） |
| [`新/`](新/) | **3** | 本次新增的入仓任务 | `design-new/job/新/<job>（新）-nodeContent.json` |
| [`不改/`](不改/) | **49** | 本次不改的 DataX 任务 | `resources/PAMS DataX Tasks/ods/<job>.json`（原样） |
| **合计** | **73** | = 仓库现有 70 + 新增 3 | — |
| [`python/`](python/) | **4** | **PyODPS 脚本**（2 改 + 2 不改），与 DataX 无关，单独成目录 | `design-new/job/{改,不改}/` |

> 70 个现有 DataX 任务 = 48 入仓（mysql→odps）+ 22 导出（odps→mysql）。其中 21 个要改、49 个不改。
> 另有 **4 个 PyODPS 作业**（100 个作业 = 48 入仓 + 22 导出 + 26 SQL + 4 Python），放在 [`python/`](python/)，说明见 [`python/README.md`](python/README.md)。

## 2. 两种规格的区别（为什么需要这个目录）

| 维度 | 旧规格（`resources/PAMS DataX Tasks/ods/*.json`） | 新规格（本目录） |
|---|---|---|
| 顶层 | 38 个键：`nodeId`/`nodeName`/`cronExpression`/`upstreams`/`owner`/`dataxSettingVO`… | **5 个键**：`type`/`version`/`steps`/`setting`/`order` |
| 读写器 | `nodeContent`（**字符串**，JSON 套 JSON）→ `job.content[0].reader/.writer` | `steps[]` 数组，用 `category: reader/writer` 区分 |
| 数据源 | `dsId`：数字 id（`75878685`） | `datasource`：名称（`PAMS_AGENT`） |
| 列清单 | **4 处**（`nodeContent` 2 处 + 外层 `columnList` 2 处，带 `index`） | **2 处**（`steps[].parameter.column`，无 `index`） |
| 限流 | `speed: {byte, channel}` | `speed: {throttle, concurrent, mbps}` |
| 调度信息 | **含** cron / upstreams / nodeType / dataxSettingVO | **不含**（需在节点上另配） |

## 3. 转换规则（旧 → 新，逐字段）

| 新字段 | 取值来源 |
|---|---|
| `type` / `version` | 常量 `"job"` / `"2.0"` |
| `steps[0]` | `nodeContent.job.content[0].reader` |
| `steps[1]` | `nodeContent.job.content[0].writer` |
| `stepType` | `mysqlreader`→`mysql`；`odpsreader`→`odps`；`odpswriter`→`odps`；`mysqlwriter`→`mysql` |
| `parameter.datasource` | `dsId` 按 `config/settings.prod.yml` 的 `data_source_mapping` 转名称 |
| `parameter.column` | 原样（**顺序不变**） |
| `parameter.partition` | 数组取第 1 个元素；字符串原样 |
| `parameter.truncate` | 原样（入仓为 `true`；导出侧为 `false`） |
| `parameter.preSql` / `postSql` / `writeMode` | 导出侧原样（数组保留数组） |
| `setting.errorLimit.record` | 常量 `"0"`（**字符串**，旧规格是数字 0） |
| `setting.speed.throttle` | 常量 `true` |
| `setting.speed.concurrent` | 旧 `speed.channel` |
| `setting.speed.mbps` | 旧 `speed.byte / 1048576`（1MB→1，2MB→2，5MB→5） |
| `order.hops` | 常量 `[{from:"Reader", to:"Writer"}]` |

### 数据源名称映射（来自 `config/settings.prod.yml`）

| dsId | datasource |
|---|---|
| `199374` | `odps_first` |
| `75878685` | `PAMS_AGENT` |
| `77328340` | `PAMS_PAYMENT` |
| `75878686` | `PAMS_PRODUCT` |
| `75878687` | `PAMS_REPORT` |
| `77034685` | `PAMS_TRANSACTION` |
| `75878607` | `PAMS_USER` |
| `213902` | `odps_first` |

## 4. 与仓库自带转换器 `pams/sync/svc.py` 的差异

仓库已有 `convert_to_dataworks()` 做同样的转换，但两处与本目录不同：

| 项 | `pams/sync/svc.py` | 本目录（按控制台样本） |
|---|---|---|
| `speed.concurrent` | 硬编码 `1` | = 旧 `speed.channel`（3/5/6/10） |
| `speed.mbps` | 取 `dataxSettingVO.bytes` | = 旧 `speed.byte / 1048576` |
| `speed.throttle` | 取 `config.reuse_throttle`（**仅 `settings.sit.yml` 为 True**；prod 未配该项 → 该分支会因 `mbps` 未定义而报 `NameError`） | 常量 `true` |

> 也就是说：仓库那个转换器实际只在 sit 可用，且在 sit 下 `mbps` 来自 `dataxSettingVO.bytes`（单位 MB）而不是 `speed.byte`。本目录按控制台真实产出对齐，因此与用户样本 100% 一致。

## 5. 使用方式

1. **控制台手工建/改节点**：进「数据开发 → 数据集成 → 脚本模式」，把对应文件内容整体粘进去。
2. **调度要另配**：新规格不含 cron、上游依赖、资源组。这些仍按 `design-new/00-改造方案总览.md` §3 的依赖表配置（例如 0.1 排在 04:05、1.1.1/1.2 依赖 0.1）。
3. **不要用它替换仓库旧规格**：`pams/cli/main.py tasks update` 认的是旧规格（`nodeContent`）。本目录只用于控制台路径，两者不混用。

## 6. 清单

### 6.1 改（21）

| # | 任务 | 方向 | 列数（旧→新） |
|---|---|---|---|
| 1 | [`dtp_pams_agent_account_book_f`](改/dtp_pams_agent_account_book_f.json) | mysql→odps | 14 → **15** |
| 2 | [`dtp_pams_agent_account_book_flow_f`](改/dtp_pams_agent_account_book_flow_f.json) | mysql→odps | 29 → **32** |
| 3 | [`dtp_pams_agent_agent_buyer_created_tax_invoice_f`](改/dtp_pams_agent_agent_buyer_created_tax_invoice_f.json) | mysql→odps | 19 → **24** |
| 4 | [`dtp_pams_agent_agent_ta_mapping_f`](改/dtp_pams_agent_agent_ta_mapping_f.json) | mysql→odps | 29 → **31** |
| 5 | [`pams_report_AttractionsSalesReport_rws`](改/pams_report_AttractionsSalesReport_rws.json) | odps→mysql | 82 → **83** |
| 6 | [`pams_report_AttractionsSalesReport_ta`](改/pams_report_AttractionsSalesReport_ta.json) | odps→mysql | 55 → **56** |
| 7 | [`pams_report_BalanceDetailReportAR`](改/pams_report_BalanceDetailReportAR.json) | odps→mysql | 32 → **34** |
| 8 | [`pams_report_BalanceDetailReportAR_TA`](改/pams_report_BalanceDetailReportAR_TA.json) | odps→mysql | 27 → **28** |
| 9 | [`pams_report_BalanceDetailReportEW`](改/pams_report_BalanceDetailReportEW.json) | odps→mysql | 35 → **38** |
| 10 | [`pams_report_BalanceDetailReportEW_TA`](改/pams_report_BalanceDetailReportEW_TA.json) | odps→mysql | 29 → **31** |
| 11 | [`pams_report_BalanceSummaryReportAR`](改/pams_report_BalanceSummaryReportAR.json) | odps→mysql | 19 → **21** |
| 12 | [`pams_report_BalanceSummaryReportAR_TA`](改/pams_report_BalanceSummaryReportAR_TA.json) | odps→mysql | 13 → **14** |
| 13 | [`pams_report_BalanceSummaryReportEW`](改/pams_report_BalanceSummaryReportEW.json) | odps→mysql | 17 → **19** |
| 14 | [`pams_report_BalanceSummaryReportEW_TA`](改/pams_report_BalanceSummaryReportEW_TA.json) | odps→mysql | 12 → **13** |
| 15 | [`pams_report_BuyerCreatedTaxInvoiceReport`](改/pams_report_BuyerCreatedTaxInvoiceReport.json) | odps→mysql | 20 → **24** |
| 16 | [`pams_report_DetailedTransactionReport`](改/pams_report_DetailedTransactionReport.json) | odps→mysql | 37 → **41** |
| 17 | [`pams_report_FixedCommissionReport_rws`](改/pams_report_FixedCommissionReport_rws.json) | odps→mysql | 68 → **75** |
| 18 | [`pams_report_FixedCommissionReport_ta`](改/pams_report_FixedCommissionReport_ta.json) | odps→mysql | 43 → **46** |
| 19 | [`pams_report_TaxInvoiceListingReport`](改/pams_report_TaxInvoiceListingReport.json) | odps→mysql | 28 → **31** |
| 20 | [`pams_report_TaxInvoiceListingReport_TA`](改/pams_report_TaxInvoiceListingReport_TA.json) | odps→mysql | 22 → **24** |
| 21 | [`report_fixed_commission_pams_bkp`](改/report_fixed_commission_pams_bkp.json) | mysql→odps | 65 → **72** |

### 6.2 新（3）

| # | 任务 | 方向 | 列数 |
|---|---|---|---|
| 1 | [`dtp_pams_agent_agent_fliptopup_fee_commodity_f`](新/dtp_pams_agent_agent_fliptopup_fee_commodity_f.json) | mysql→odps | 14 |
| 2 | [`dtp_pams_agent_agent_fliptopup_fee_f`](新/dtp_pams_agent_agent_fliptopup_fee_f.json) | mysql→odps | 22 |
| 3 | [`dtp_pams_agent_agent_order_invoice_mapping_f`](新/dtp_pams_agent_agent_order_invoice_mapping_f.json) | mysql→odps | 6 |

### 6.3 不改（49）

按方向分两组，全部为原样转换（列清单与仓库完全一致）：

- **入仓（mysql→odps）43 个**：`dtp_pams_agent_account_withdrawal_admin_fee`、`dtp_pams_agent_agent_commission_calculate_attribute_f`、`dtp_pams_agent_agent_commission_commodity_binding_f`、`dtp_pams_agent_agent_commission_commodity_catalog_f`、`dtp_pams_agent_agent_commission_fee_commodity_f`、`dtp_pams_agent_agent_commission_fee_f`、`dtp_pams_agent_agent_commission_order_commodity_attribute_f`、`dtp_pams_agent_agent_commission_order_commodity_catalog_f`、`dtp_pams_agent_agent_commission_order_commodity_f`、`dtp_pams_agent_agent_commission_order_f`、`dtp_pams_agent_agent_commission_template_f`、`dtp_pams_agent_agent_dictionary_f`、`dtp_pams_agent_agent_sub_ta_profile_f`、`dtp_pams_agent_agent_sub_ta_relation_f`、`dtp_pams_agent_agent_ta_company_info_f`、`dtp_pams_paymt_pay_trans_order_detail_f`、`dtp_pams_paymt_payment_gateway_config_f`、`dtp_pams_paymt_payment_mpgs_trans_record_f`、`dtp_pams_paymt_payment_order_f`、`dtp_pams_paymt_payment_sub_order_f`、`dtp_pams_prod_prod_common_config_f`、`dtp_pams_prod_prod_config_booking_category_f`、`dtp_pams_prod_prod_content_f`、`dtp_pams_prod_prod_galaxy_plu_basic_f`、`dtp_pams_prod_prod_galaxy_sub_item_plu_f`、`dtp_pams_prod_prod_offer_attribute_f`、`dtp_pams_prod_prod_offer_detail_f`、`dtp_pams_prod_prod_offer_detail_group_f`、`dtp_pams_prod_prod_offer_profile_f`、`dtp_pams_report_report_fixed_commission_support_f_prd`、`dtp_pams_trans_trans_order_customer_f`、`dtp_pams_trans_trans_order_delivery_f`、`dtp_pams_trans_trans_order_f`、`dtp_pams_trans_trans_order_fee_f`、`dtp_pams_trans_trans_order_offer_f`、`dtp_pams_trans_trans_order_offer_spec_f`、`dtp_pams_trans_trans_order_spec_f`、`dtp_pams_trans_trans_sub_order_product_f`、`dtp_pams_trans_trans_sub_order_product_fee_f`、`dtp_pams_trans_trans_sub_order_product_spec_f`、`dtp_pams_trans_trans_template_instance_f`、`dtp_pams_user_user_role_f`、`dtp_pams_user_user_user_role_f`

- **导出（odps→mysql）6 个**：`pams_report_AttendanceIncentiveReport`、`pams_report_AttendanceIncentiveReport_TA`、`pams_report_AttractionExpiredReport`、`pams_report_AttractionTransactionReport`、`pams_report_SalesIncentiveReport`、`pams_report_SalesIncentiveReport_TA`

## 7. 自我验证

| 检查 | 结果 |
|---|---|
| 与你提供的控制台样本结构比对（`dtp_pams_agent_agent_fliptopup_fee_commodity_f`） | **`dict ==` 为 True**（逐字段相等） |
| 73 个文件 JSON 可解析 | 73/73 ✅ |
| 顶层键 = `{type,version,steps,setting,order}` | 73/73 ✅ |
| `steps` 两段、`category` 为 reader/writer | 73/73 ✅ |
| `datasource` 全部在已知 7 个名称内 | 73/73 ✅ |
| 无残留旧字段（`dsId`/`columnList`/`nodeContent`/`executeMethod`） | 73/73 ✅ |
| reader/writer 列数相等且非空 | 73/73 ✅ |
| `speed` = `{throttle,concurrent,mbps}`、`errorLimit.record="0"` | 73/73 ✅ |
| 「改」的列数不少于仓库原值（无倒退） | 21/21 ✅ |

---

## 8. 覆盖生产配置前必须先比对（PENG 2026-11-09 审查提出）

本目录的 73 个 JSON 都是**按仓库里的副本**转换生成的（`resources/PAMS DataX Tasks/ods/`）。但仓库副本**已知会落后于生产**（队列里已有实例：`dtp_pams_agent_account_book_flow_f` 的仓库 JSON 29 列不含 `SOURCE_ACCOUNT_BOOK_ID`，而生产可能已抽）。

**因此覆盖生产任务之前，必须**：

1. 从生产导出该任务的当前配置（控制台「脚本模式」或 OpenAPI `GetFile`），与本目录同名文件逐列对比；
2. 特别关注 `dtp_pams_agent_account_book_flow_f`：**列契约 §11 写的是「若缺才追加」**，如果生产已含 `SOURCE_ACCOUNT_BOOK_ID`，直接套用本目录的文件会造成**重复列**，或把生产上的其它改动冲掉；
3. 对比结果写进发布单后再覆盖。

## 9. 注意

- **`213902` 与 `199374` 都映射到 `odps_first`**：两者都指向同一个 MaxCompute 数据源（`rws_pams_report_prd`），所以导出（读 dws）和入仓（写 dtp）用的是同一个 datasource 名。
- **导出侧的 `preSql` 是数组**（如 `["truncate table report_xxx;"]`），本目录保留数组原样；部分任务还有 `postSql`（往 `report_common_config` 插配置），也原样保留。
- **`truncate` 语义**：入仓 48 个为 `true`（全量覆盖）；导出侧 writer 是 mysql，无 `truncate` 概念，故为 `false`。
