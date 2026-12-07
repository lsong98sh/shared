-- ---------------------------------------------------------------------------
-- key      : B055
-- job      : dtp_pams_prod_ticket_product_detail_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_product_ticket_product_detail
-- source   : logical_db=product  mysql_table=ticket_product_detail
-- columns  : 26
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `PLU_CODE` AS `plu_code`,
       `PLU_NAME` AS `plu_name`,
       `PLU_DESC` AS `plu_desc`,
       `TICKET_TYPE` AS `ticket_type`,
       `TICKET_SUB_TYPE` AS `ticket_sub_type`,
       `THEME_PARK` AS `theme_park`,
       `AGE_GROUP` AS `age_group`,
       `AGE_SUB_GROUP_ID` AS `age_sub_group_id`,
       `VALIDITY` AS `validity`,
       `VALIDITY_TO_DATE` AS `validity_to_date`,
       `VALIDITY_DESC` AS `validity_desc`,
       `SALE_START_DATE` AS `sale_start_date`,
       `SALE_END_DATE` AS `sale_end_date`,
       `STATUS` AS `status`,
       `PACKAGE_PLU_CODE` AS `package_plu_code`,
       `BME_PRODUCT_NO` AS `bme_product_no`,
       `ORIGIN_ID` AS `origin_id`,
       `CREATED_TIME` AS `created_time`,
       `MODIFY_TIME` AS `modify_time`,
       `ORIGIN_PLU_KIND` AS `origin_plu_kind`,
       `UPDATE_FLAG` AS `update_flag`,
       `ADMISSION` AS `admission`,
       `EVENT_CODE` AS `event_code`,
       `group_ticket` AS `group_ticket`,
       `max_group_admits` AS `max_group_admits`
FROM `ticket_product_detail`;
