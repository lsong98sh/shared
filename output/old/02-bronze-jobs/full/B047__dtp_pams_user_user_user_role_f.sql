-- ---------------------------------------------------------------------------
-- key      : B047
-- job      : dtp_pams_user_user_user_role_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_user_user_user_role
-- source   : logical_db=user  mysql_table=user_user_role
-- columns  : 2
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `USER_CODE` AS `user_code`,
       `ROLE_CODE` AS `role_code`
FROM `user_user_role`;
