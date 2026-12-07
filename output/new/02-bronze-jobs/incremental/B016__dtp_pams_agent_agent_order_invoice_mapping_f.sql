-- ---------------------------------------------------------------------------
-- key      : B016
-- job      : dtp_pams_agent_agent_order_invoice_mapping_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : parms.bronze_raw_agent_agent_order_invoice_mapping
-- source   : logical_db=agent  mysql_table=agent_order_invoice_mapping
-- columns  : 6
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `id` AS `id`,
       `order_no` AS `order_no`,
       `invoice_type` AS `invoice_type`,
       `invoice_no` AS `invoice_no`,
       `create_time` AS `create_time`,
       `update_time` AS `update_time`
FROM `agent_order_invoice_mapping`;
