# 09-orchestration · 部署说明（legacy）

## 结构：三个阶段，一个 trigger

```
pl_pams_daily_master           ← 唯一挂 schedule（每天 00:20）
│
├─【阶段1 同步】 6 条，串行（限流）
│   pl_P1_ingest_agent            15 张
│   pl_P1_ingest_payment           4 张
│   pl_P1_ingest_product           5 张
│   pl_P1_ingest_report            1 张
│   pl_P1_ingest_transaction      10 张
│   pl_P1_ingest_user              2 张
│
├─【阶段2 计算】 10 层，层间串行、层内并行（按血缘分层）
│   pl_P2_L00_compute
│   pl_P2_L01_compute
│   pl_P2_L02_compute
│   pl_P2_L03_compute
│   pl_P2_L04_compute
│   pl_P2_L05_compute
│   pl_P2_L06_compute
│   pl_P2_L07_compute
│   pl_P2_L08_compute
│   pl_P2_L09_compute
│
└─【阶段3 出报表】 16 张 _mf 并行
    pl_P3_export
```

| 路径 | 内容 |
|---|---|
| `pipelines/` | 18 条 Data Pipeline JSON |
| `triggers/` | 1 个 Schedule，挂 master，00:20 |
| `manifests/item-map.csv` | 作业 → notebook 名 → 待填 item id |
| `00-dag.md` | 层级表 + 跨轮依赖清单 |

## 为什么这样编排

**从定时任务改成血缘编排**：原来报表各自挂 cron，谁先谁后靠人算时间差；
现在从 DataWorks 的 `prerequisites` + 表血缘算出 DAG，层内并行、层间全序。

**阶段屏障**：P3 要等 P2 全部完成才开始，保证门户读到的是同一时点的一套报表。

**P1 串行**：每条入库 pipeline 内部已有多个并发 notebook，6 条并跑会撞容量上限。

## 部署前必须替换的占位符

`@@WORKSPACE_ID@@`、`@@NB_<KEY>@@`、`@@PL_<pipeline name>@@`、`@@ENV@@`。

1. 建 notebook（名字取 `manifests/item-map.csv` 的 `notebook_name`）
2. 把真实 id 填进 `item-map.csv`
3. 建 pipeline，拿 id
4. 替换 JSON 里的占位符
5. 建 trigger

## 失败策略

每个 activity `retry=2`、间隔 60s；`dependsOn` 只写 `Succeeded`，失败即停。
半截数据比没数据更危险。

## 补跑

Fabric 不支持"从断点续跑"，但每段 pipeline 可单独重跑，且作业全部幂等：
- bronze：Delta `MERGE`（无主键表全量覆盖）
- silver/gold：`CREATE OR REPLACE ... AS SELECT`
- export：先 truncate 再写，写完校验行数

失败在 `pl_P2_L05_compute` → 只重跑这一条，再依次跑 L06…L09，最后 `pl_P3_export`。
