-- ---------------------------------------------------------------------------
-- key      : B033
-- job      : dtp_pams_prod_prod_offer_detail_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : bme.bronze_raw_product_prod_offer_detail
-- source   : logical_db=product  mysql_table=prod_offer_detail
-- columns  : 7
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `OFFER_NO` AS `offer_no`,
       `PROD_NO` AS `prod_no`,
       `CREATE_TIME` AS `create_time`,
       `GROUP_ID` AS `group_id`,
       `UPDATE_TIME` AS `update_time`,
       `SEQUENCE` AS `sequence`
FROM `prod_offer_detail`;
