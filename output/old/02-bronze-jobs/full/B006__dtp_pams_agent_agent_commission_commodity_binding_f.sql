-- ---------------------------------------------------------------------------
-- key      : B006
-- job      : dtp_pams_agent_agent_commission_commodity_binding_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_commodity_binding
-- source   : logical_db=agent  mysql_table=agent_commission_commodity_binding
-- columns  : 14
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `binding_id` AS `binding_id`,
       `tpl_id` AS `tpl_id`,
       `commodity_type` AS `commodity_type`,
       `commodity_spec_id` AS `commodity_spec_id`,
       `commodity_order` AS `commodity_order`,
       `status` AS `status`,
       `status_time` AS `status_time`,
       `create_staff` AS `create_staff`,
       `create_time` AS `create_time`,
       `theme_park_code` AS `theme_park_code`,
       `commodity_description` AS `commodity_description`,
       `commodity_catalog_id` AS `commodity_catalog_id`,
       `usage_scope` AS `usage_scope`
FROM `agent_commission_commodity_binding`;
