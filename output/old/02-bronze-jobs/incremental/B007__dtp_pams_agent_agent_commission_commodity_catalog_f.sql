-- ---------------------------------------------------------------------------
-- key      : B007
-- job      : dtp_pams_agent_agent_commission_commodity_catalog_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_commodity_catalog
-- source   : logical_db=agent  mysql_table=agent_commission_commodity_catalog
-- columns  : 12
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `commodity_type` AS `commodity_type`,
       `commodity_spec_id` AS `commodity_spec_id`,
       `parent_commodity_spec_type` AS `parent_commodity_spec_type`,
       `parent_commodity_spec_id` AS `parent_commodity_spec_id`,
       `create_time` AS `create_time`,
       `theme_park_code` AS `theme_park_code`,
       `commodity_description` AS `commodity_description`,
       `commodity_catalog_id` AS `commodity_catalog_id`,
       `commodity_path` AS `commodity_path`,
       `root_commodity_spec_type` AS `root_commodity_spec_type`,
       `root_commodity_spec_id` AS `root_commodity_spec_id`
FROM `agent_commission_commodity_catalog`;
