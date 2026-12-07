-- ---------------------------------------------------------------------------
-- key      : B014
-- job      : dtp_pams_agent_agent_commission_template_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_template
-- source   : logical_db=agent  mysql_table=agent_commission_template
-- columns  : 17
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `tpl_id` AS `tpl_id`,
       `commission_name` AS `commission_name`,
       `commission_type` AS `commission_type`,
       `commission_scheme` AS `commission_scheme`,
       `commission_value` AS `commission_value`,
       `usage_scope` AS `usage_scope`,
       `status` AS `status`,
       `status_time` AS `status_time`,
       `create_staff` AS `create_staff`,
       `create_time` AS `create_time`,
       `effective_date` AS `effective_date`,
       `expiry_date` AS `expiry_date`,
       `caluculate_cycle` AS `caluculate_cycle`,
       `use_status` AS `use_status`,
       `modify_staff` AS `modify_staff`,
       `tpl_version` AS `tpl_version`
FROM `agent_commission_template`;
