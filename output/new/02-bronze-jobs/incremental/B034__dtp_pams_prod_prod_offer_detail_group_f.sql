-- ---------------------------------------------------------------------------
-- key      : B034
-- job      : dtp_pams_prod_prod_offer_detail_group_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : bme.bronze_raw_product_prod_offer_detail_group
-- source   : logical_db=product  mysql_table=prod_offer_detail_group
-- columns  : 8
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `OFFER_NO` AS `offer_no`,
       `GROUP_NAME` AS `group_name`,
       `GROUP_TYPE` AS `group_type`,
       `MIN_QUANTITY` AS `min_quantity`,
       `MAX_QUANTITY` AS `max_quantity`,
       `CREATE_TIME` AS `create_time`,
       `UPDATE_TIME` AS `update_time`
FROM `prod_offer_detail_group`;
