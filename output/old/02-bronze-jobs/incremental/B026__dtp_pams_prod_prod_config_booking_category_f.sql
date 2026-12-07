-- ---------------------------------------------------------------------------
-- key      : B026
-- job      : dtp_pams_prod_prod_config_booking_category_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_product_prod_config_booking_category
-- source   : logical_db=product  mysql_table=prod_config_booking_category
-- columns  : 10
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `BOOKING_CATEGORY_CODE` AS `booking_category_code`,
       `BOOKING_CATEGORY_NAME` AS `booking_category_name`,
       `BOOKING_CATEGORY_DESC` AS `booking_category_desc`,
       `STATUS` AS `status`,
       `DIS_ORDER` AS `dis_order`,
       `CREATE_TIME` AS `create_time`,
       `UPDATE_TIME` AS `update_time`,
       `BOOKING_CATEGORY_TYPE` AS `booking_category_type`,
       `PEAK_PERIOD_SHOW` AS `peak_period_show`
FROM `prod_config_booking_category`;
