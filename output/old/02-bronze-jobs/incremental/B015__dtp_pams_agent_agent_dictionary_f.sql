-- ---------------------------------------------------------------------------
-- key      : B015
-- job      : dtp_pams_agent_agent_dictionary_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_dictionary
-- source   : logical_db=agent  mysql_table=agent_dictionary
-- columns  : 9
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `DICT_TYPE` AS `dict_type`,
       `DICT_TYPE_NAME` AS `dict_type_name`,
       `DICT_SUB_TYPE` AS `dict_sub_type`,
       `DICT_SUB_TYPE_NAME` AS `dict_sub_type_name`,
       `DICT_ID` AS `dict_id`,
       `DICT_NAME` AS `dict_name`,
       `STATUS` AS `status`,
       `CREATE_TIME` AS `create_time`
FROM `agent_dictionary`;
