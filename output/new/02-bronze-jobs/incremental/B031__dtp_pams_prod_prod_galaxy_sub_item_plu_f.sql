-- ---------------------------------------------------------------------------
-- key      : B031
-- job      : dtp_pams_prod_prod_galaxy_sub_item_plu_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : bme.bronze_raw_product_prod_galaxy_sub_item_plu
-- source   : logical_db=product  mysql_table=prod_galaxy_sub_item_plu
-- columns  : 32
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `PACKAGE_PLU_CODE` AS `package_plu_code`,
       `PLU_CODE` AS `plu_code`,
       `PROGRAM_ID` AS `program_id`,
       `CREATED_TIME` AS `created_time`,
       `MODIFY_TIME` AS `modify_time`,
       `PLU_NAME` AS `plu_name`,
       `PLU_DESC` AS `plu_desc`,
       `TICKET_SUB_TYPE` AS `ticket_sub_type`,
       `TICKET_TYPE` AS `ticket_type`,
       `AGE_GROUP` AS `age_group`,
       `UNIT_PRICE` AS `unit_price`,
       `VALIDITY` AS `validity`,
       `SALE_START_DATE` AS `sale_start_date`,
       `SALE_END_DATE` AS `sale_end_date`,
       `STATUS` AS `status`,
       `PLU_VERSION` AS `plu_version`,
       `ALTERNATIVE_PLU_CODE` AS `alternative_plu_code`,
       `UPDATE_FLAG` AS `update_flag`,
       `VALIDITY_DESC` AS `validity_desc`,
       `FUTURE_FLAG` AS `future_flag`,
       `GST` AS `gst`,
       `EFFECTIVE_DAY` AS `effective_day`,
       `ADMISSION` AS `admission`,
       `THEME_PARK` AS `theme_park`,
       `EVENT_TYPE_ID` AS `event_type_id`,
       `ORIGIN_PLU_KIND` AS `origin_plu_kind`,
       `ITEM_QTY` AS `item_qty`,
       `VALIDITY_TO_DATE` AS `validity_to_date`,
       `PLU_TYPE` AS `plu_type`,
       `MAX_GROUP_ADMITS` AS `max_group_admits`,
       `AGE_SUB_GROUP_ID` AS `age_sub_group_id`
FROM `prod_galaxy_sub_item_plu`;
