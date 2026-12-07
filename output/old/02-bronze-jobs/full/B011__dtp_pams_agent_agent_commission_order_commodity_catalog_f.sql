-- ---------------------------------------------------------------------------
-- key      : B011
-- job      : dtp_pams_agent_agent_commission_order_commodity_catalog_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_order_commodity_catalog
-- source   : logical_db=agent  mysql_table=agent_commission_order_commodity_catalog
-- columns  : 8
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `order_commodity_catalog_id` AS `order_commodity_catalog_id`,
       `order_no` AS `order_no`,
       `commodity_spec_id` AS `commodity_spec_id`,
       `commodity_type` AS `commodity_type`,
       `parent_commodity_spec_type` AS `parent_commodity_spec_type`,
       `parent_commodity_spec_id` AS `parent_commodity_spec_id`,
       `ID` AS `id`,
       `commodity_path` AS `commodity_path`
FROM `agent_commission_order_commodity_catalog`;
