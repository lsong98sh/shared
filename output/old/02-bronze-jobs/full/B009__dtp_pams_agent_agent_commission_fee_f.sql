-- ---------------------------------------------------------------------------
-- key      : B009
-- job      : dtp_pams_agent_agent_commission_fee_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_fee
-- source   : logical_db=agent  mysql_table=agent_commission_fee
-- columns  : 22
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `fee_id` AS `fee_id`,
       `agent_id` AS `agent_id`,
       `order_no` AS `order_no`,
       `commission_type` AS `commission_type`,
       `commission_fee_amount` AS `commission_fee_amount`,
       `commission_tax_amount` AS `commission_tax_amount`,
       `commission_status` AS `commission_status`,
       `commission_status_time` AS `commission_status_time`,
       `description` AS `description`,
       `create_time` AS `create_time`,
       `tpl_id` AS `tpl_id`,
       `fee_start_date` AS `fee_start_date`,
       `fee_end_date` AS `fee_end_date`,
       `status` AS `status`,
       `status_time` AS `status_time`,
       `report_file` AS `report_file`,
       `report_file_path` AS `report_file_path`,
       `calculation_cycle` AS `calculation_cycle`,
       `COMMISSION_GST_AMOUNT` AS `commission_gst_amount`,
       `file_status` AS `file_status`,
       `file_source_name` AS `file_source_name`
FROM `agent_commission_fee`;
