-- ---------------------------------------------------------------------------
-- key      : B005
-- job      : dtp_pams_agent_agent_commission_calculate_attribute_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : parms.bronze_raw_agent_agent_commission_calculate_attribute
-- source   : logical_db=agent  mysql_table=agent_commission_calculate_attribute
-- columns  : 8
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `attr_id` AS `attr_id`,
       `agent_id` AS `agent_id`,
       `attr_name` AS `attr_name`,
       `attr_value` AS `attr_value`,
       `status` AS `status`,
       `status_time` AS `status_time`,
       `create_time` AS `create_time`
FROM `agent_commission_calculate_attribute`;
