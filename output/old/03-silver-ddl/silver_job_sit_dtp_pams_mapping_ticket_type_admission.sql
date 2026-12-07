-- ---------------------------------------------------------------------------
-- layer    : silver (reference)
-- target   : parms.silver_job_sit_dtp_pams_mapping_ticket_type_admission
-- readers  : S013
-- source   : rws_ods_prd.dtp_pams_mapping_ticket_type_admission（2 列 + ds）
-- seed     : 从 rws_ods_prd 导出 CSV 后一次性灌入
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dtp_pams_mapping_ticket_type_admission (
  `ticket_type` STRING COMMENT '票种',
  `day_admission` STRING COMMENT '按日入园标识'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
