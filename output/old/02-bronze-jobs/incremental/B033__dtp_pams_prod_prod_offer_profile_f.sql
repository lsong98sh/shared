-- ---------------------------------------------------------------------------
-- key      : B033
-- job      : dtp_pams_prod_prod_offer_profile_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_product_prod_offer_profile
-- source   : logical_db=product  mysql_table=prod_offer_profile
-- columns  : 24
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `OFFER_NO` AS `offer_no`,
       `OFFER_TYPE` AS `offer_type`,
       `OFFER_NAME` AS `offer_name`,
       `STATUS` AS `status`,
       `CONTENT_ID` AS `content_id`,
       `CREATE_TIME` AS `create_time`,
       `VALID_DATE_FROM` AS `valid_date_from`,
       `VALID_DATE_TO` AS `valid_date_to`,
       `PUBLISH_TIME` AS `publish_time`,
       `UNPUBLISH_TIME` AS `unpublish_time`,
       `CREATE_BY` AS `create_by`,
       `PRE_PRICE` AS `pre_price`,
       `OFFER_IDENTIFIER` AS `offer_identifier`,
       `PUBLISH_FLAG` AS `publish_flag`,
       `ADVANCE_VALID_DATE_FROM` AS `advance_valid_date_from`,
       `ADVANCE_VALID_DATE_TO` AS `advance_valid_date_to`,
       `UPDATE_TIME` AS `update_time`,
       `OFFER_MASK` AS `offer_mask`,
       `FINISHED` AS `finished`,
       `OFFER_DESCRIPTION` AS `offer_description`,
       `SALE_START_DATE` AS `sale_start_date`,
       `SALE_END_DATE` AS `sale_end_date`,
       `ticket_from` AS `ticket_from`
FROM `prod_offer_profile`;
