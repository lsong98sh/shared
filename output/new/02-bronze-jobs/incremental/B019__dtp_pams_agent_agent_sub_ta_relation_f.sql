-- ---------------------------------------------------------------------------
-- key      : B019
-- job      : dtp_pams_agent_agent_sub_ta_relation_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : parms.bronze_raw_agent_agent_sub_ta_relation
-- source   : logical_db=agent  mysql_table=agent_sub_ta_relation
-- columns  : 7
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `ta_id` AS `ta_id`,
       `sub_ta_id` AS `sub_ta_id`,
       `status` AS `status`,
       `create_time` AS `create_time`,
       `update_time` AS `update_time`,
       `enable` AS `enable`
FROM `agent_sub_ta_relation`;
