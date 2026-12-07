-- ---------------------------------------------------------------------------
-- key      : B027
-- job      : dtp_pams_prod_prod_content_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_product_prod_content
-- source   : logical_db=product  mysql_table=prod_content
-- columns  : 9
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `RESOURCE_TYPE` AS `resource_type`,
       `RESOURCE_NO` AS `resource_no`,
       `CONTENT_TYPE` AS `content_type`,
       `CONTENT_LANGUAGE` AS `content_language`,
       `CONTENT_VALUE` AS `content_value`,
       `CONTENT_DESCRIPTION` AS `content_description`,
       `CREATE_TIME` AS `create_time`,
       `UPDATE_TIME` AS `update_time`
FROM `prod_content`;
