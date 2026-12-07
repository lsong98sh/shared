-- ---------------------------------------------------------------------------
-- key      : B010
-- job      : dtp_pams_agent_agent_commission_order_commodity_attribute_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_order_commodity_attribute
-- source   : logical_db=agent  mysql_table=agent_commission_order_commodity_attribute
-- columns  : 4
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `order_commodity_id` AS `order_commodity_id`,
       `attr_name` AS `attr_name`,
       `attr_value` AS `attr_value`
FROM `agent_commission_order_commodity_attribute`;
