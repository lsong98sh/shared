-- ---------------------------------------------------------------------------
-- key      : B025
-- job      : dtp_pams_prod_prod_common_config_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_product_prod_common_config
-- source   : logical_db=product  mysql_table=prod_common_config
-- columns  : 19
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `TYPE` AS `type`,
       `TYPE_NAME` AS `type_name`,
       `SUB_TYPE` AS `sub_type`,
       `SUB_TYPE_NAME` AS `sub_type_name`,
       `FUNC` AS `func`,
       `FUNC_NAME` AS `func_name`,
       `SUB_FUNC` AS `sub_func`,
       `SUB_FUN_NAME` AS `sub_fun_name`,
       `ITEM` AS `item`,
       `ITEM_NAME` AS `item_name`,
       `ITEM_VALUE` AS `item_value`,
       `REMARKS` AS `remarks`,
       `STUFF_ID` AS `stuff_id`,
       `START_TIME` AS `start_time`,
       `END_TIME` AS `end_time`,
       `STATUS` AS `status`,
       `CREATE_TIME` AS `create_time`,
       `MODIFY_TIME` AS `modify_time`
FROM `prod_common_config`;
