-- ---------------------------------------------------------------------------
-- key      : B046
-- job      : dtp_pams_user_user_role_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_user_user_role
-- source   : logical_db=user  mysql_table=user_role
-- columns  : 12
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `ROLE_CODE` AS `role_code`,
       `ROLE_NAME` AS `role_name`,
       `ROLE_TYPE` AS `role_type`,
       `ACCESS_TOKEN_VALID_SECOND` AS `access_token_valid_second`,
       `REFRESH_TOKEN_VALID_SECOND` AS `refresh_token_valid_second`,
       `REMARKS` AS `remarks`,
       `STATUS` AS `status`,
       `CREATED_DATE` AS `created_date`,
       `UPDATE_DATE` AS `update_date`,
       `TWO_FACTOR_AUTH` AS `two_factor_auth`,
       `CREATE_BY` AS `create_by`
FROM `user_role`;
