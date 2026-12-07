-- ---------------------------------------------------------------------------
-- key      : B032
-- job      : dtp_pams_prod_prod_offer_attribute_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : bme.bronze_raw_product_prod_offer_attribute
-- source   : logical_db=product  mysql_table=prod_offer_attribute
-- columns  : 7
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ATTR_ID` AS `attr_id`,
       `OFFER_NO` AS `offer_no`,
       `ATTR_NAME` AS `attr_name`,
       `ATTR_GROUP` AS `attr_group`,
       `ATTR_VALUE` AS `attr_value`,
       `CREATE_TIME` AS `create_time`,
       `PROD_NO` AS `prod_no`
FROM `prod_offer_attribute`;
