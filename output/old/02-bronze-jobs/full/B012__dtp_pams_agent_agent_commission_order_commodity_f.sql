-- ---------------------------------------------------------------------------
-- key      : B012
-- job      : dtp_pams_agent_agent_commission_order_commodity_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_order_commodity
-- source   : logical_db=agent  mysql_table=agent_commission_order_commodity
-- columns  : 14
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `order_commodity_id` AS `order_commodity_id`,
       `order_no` AS `order_no`,
       `commodity_type` AS `commodity_type`,
       `commodity_spec_id` AS `commodity_spec_id`,
       `commodity_inst_id` AS `commodity_inst_id`,
       `commodity_start_date` AS `commodity_start_date`,
       `commodity_fee_amount` AS `commodity_fee_amount`,
       `commodity_status` AS `commodity_status`,
       `commodity_status_time` AS `commodity_status_time`,
       `attendance_number` AS `attendance_number`,
       `order_commodity_catalog_id` AS `order_commodity_catalog_id`,
       `commission_status` AS `commission_status`,
       `commission_status_time` AS `commission_status_time`
FROM `agent_commission_order_commodity`;
