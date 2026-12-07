-- ---------------------------------------------------------------------------
-- key      : B017
-- job      : dtp_pams_agent_agent_reconcile_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : parms.bronze_raw_agent_agent_reconcile
-- source   : logical_db=agent  mysql_table=agent_reconcile
-- columns  : 18
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `id` AS `id`,
       `invoice_no` AS `invoice_no`,
       `customer_id` AS `customer_id`,
       `gst_no` AS `gst_no`,
       `invoice_date` AS `invoice_date`,
       `theme_park` AS `theme_park`,
       `commission_amt` AS `commission_amt`,
       `commission_gst_amt` AS `commission_gst_amt`,
       `gst_speed_type_key` AS `gst_speed_type_key`,
       `comm_speed_type_key` AS `comm_speed_type_key`,
       `ta_name` AS `ta_name`,
       `commission_type` AS `commission_type`,
       `commission_payment_type` AS `commission_payment_type`,
       `create_time` AS `create_time`,
       `update_time` AS `update_time`,
       `sub_invoice_no` AS `sub_invoice_no`,
       `gst_rate` AS `gst_rate`,
       `source_system` AS `source_system`
FROM `agent_reconcile`;
