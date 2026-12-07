# 每日 DAG（old2）

入湖由外部 **EDH_RAW** 链路完成；本工程从**更正层**启动。

```
pl_P2_L00_correct
pl_P2_L00_compute
pl_P2_L01_compute
pl_P2_L02_compute
pl_P2_L03_compute
pl_P2_L04_compute
pl_P2_L05_compute
pl_P2_L06_compute
pl_P2_L07_compute
pl_P2_L08_compute
pl_P3_export
```

## 各段作业数

| pipeline | 层 | 作业数 |
|---|---|---|
| pl_P2_L00_compute | 计算 L00 | 2 |
| pl_P2_L00_correct | 计算 L00 | 3 |
| pl_P2_L01_compute | 计算 L01 | 4 |
| pl_P2_L02_compute | 计算 L02 | 1 |
| pl_P2_L03_compute | 计算 L03 | 1 |
| pl_P2_L04_compute | 计算 L04 | 2 |
| pl_P2_L05_compute | 计算 L05 | 3 |
| pl_P2_L06_compute | 计算 L06 | 3 |
| pl_P2_L07_compute | 计算 L07 | 1 |
| pl_P2_L08_compute | 计算 L08 | 1 |
| pl_P3_export | 出湖 | 16 |

## 更正层说明

原来下沉到入湖作业的 3 处修改，改为 silver 更正表 + UPDATE/DELETE：

| 作业 | 更正表 | 动作 |
|---|---|---|
| S031 | `silver_job_sit_correct_trans_order` | 6 条 UPDATE 订正 trans_time |
| S032 | `silver_job_sit_correct_agent_buyer_created_tax_invoice` | DELETE status='stop' |
| S033 | `silver_job_sit_correct_paymt_payment_mpgs_trans_record` | DELETE id=355049 |
