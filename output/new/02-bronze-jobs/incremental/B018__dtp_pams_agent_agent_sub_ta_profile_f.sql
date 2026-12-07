-- ---------------------------------------------------------------------------
-- key      : B018
-- job      : dtp_pams_agent_agent_sub_ta_profile_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : parms.bronze_raw_agent_agent_sub_ta_profile
-- source   : logical_db=agent  mysql_table=agent_sub_ta_profile
-- columns  : 13
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `full_name` AS `full_name`,
       `email` AS `email`,
       `company_name` AS `company_name`,
       `country` AS `country`,
       `address` AS `address`,
       `create_time` AS `create_time`,
       `update_time` AS `update_time`,
       `status` AS `status`,
       `phone_country` AS `phone_country`,
       `phone` AS `phone`,
       `mobile_country` AS `mobile_country`,
       `mobile_number` AS `mobile_number`
FROM `agent_sub_ta_profile`;
