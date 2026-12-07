-- ---------------------------------------------------------------------------
-- 参考表 seed（一次性执行；不参与每日调度）
--
-- 这些表在 DataWorks 里由 copy_data_script_prd.sql 从另一个项目 rws_ods_prd 拷入，
-- 不是 ETL 产出、也不是 MySQL 直采。rws_ods_prd 不在本次迁移范围。
-- 上线前必须由业务方从源项目导出数据再灌进来，否则读它的作业拿到空结果。
-- ---------------------------------------------------------------------------

-- silver_job_sit_dtp_pams_mapping_ticket_type_admission: 从 rws_ods_prd 导出 CSV 后一次性灌入
--   INSERT INTO parms.silver_job_sit_dtp_pams_mapping_ticket_type_admission SELECT * FROM <导出文件>;

-- silver_job_sit_dws_pams_transaction_date_for_balance_summary_report: 从 rws_ods_prd 导出 CSV 后一次性灌入
--   INSERT INTO parms.silver_job_sit_dws_pams_transaction_date_for_balance_summary_report SELECT * FROM <导出文件>;

-- silver_job_sit_report_detail_transaction_support: 从 rws_ods_prd 导出 CSV 后一次性灌入
--   INSERT INTO parms.silver_job_sit_report_detail_transaction_support SELECT * FROM <导出文件>;

-- silver_job_sit_dws_gly_bme_report_ticket_expired: 从 rws_ads_prd 导出 CSV 后一次性灌入
--   INSERT INTO parms.silver_job_sit_dws_gly_bme_report_ticket_expired SELECT * FROM <导出文件>;

-- silver_job_sit_dws_pams_update_transaction_date_for_regeneration_pfc_pcc: 从 rws_ods_prd 导出 CSV 后一次性灌入
--   INSERT INTO parms.silver_job_sit_dws_pams_update_transaction_date_for_regeneration_pfc_pcc SELECT * FROM <导出文件>;
