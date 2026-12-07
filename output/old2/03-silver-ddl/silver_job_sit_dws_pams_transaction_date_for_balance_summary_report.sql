-- ---------------------------------------------------------------------------
-- layer    : silver (reference)
-- target   : parms.silver_job_sit_dws_pams_transaction_date_for_balance_summary_report
-- readers  : S012
-- source   : rws_ods_prd.dws_pams_transaction_date_for_balance_summary_report（2 列）
-- seed     : 从 rws_ods_prd 导出 CSV 后一次性灌入
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_pams_transaction_date_for_balance_summary_report (
  `pams_booking_id` STRING COMMENT 'PAMS 订单号',
  `ori_transaction_date` STRING COMMENT '原始交易日期'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
