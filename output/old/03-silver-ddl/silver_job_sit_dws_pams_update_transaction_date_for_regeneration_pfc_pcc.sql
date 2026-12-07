-- ---------------------------------------------------------------------------
-- layer    : silver (reference)
-- target   : parms.silver_job_sit_dws_pams_update_transaction_date_for_regeneration_pfc_pcc
-- readers  : S001
-- source   : rws_ods_prd.dws_pams_update_transaction_date_for_regeneration_pfc_pcc（3 列）
-- seed     : 从 rws_ods_prd 导出 CSV 后一次性灌入
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_pams_update_transaction_date_for_regeneration_pfc_pcc (
  `pams_booking_id` STRING,
  `customer_name` STRING,
  `re_generate_transaction_date` STRING

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
