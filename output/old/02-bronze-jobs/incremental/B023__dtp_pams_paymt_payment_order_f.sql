-- ---------------------------------------------------------------------------
-- key      : B023
-- job      : dtp_pams_paymt_payment_order_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_payment_payment_order
-- source   : logical_db=payment  mysql_table=payment_order
-- columns  : 13
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `EXTERNAL_ORDER_NO` AS `external_order_no`,
       `SOURCE` AS `source`,
       `MONTH` AS `month`,
       `MEMBER_NO` AS `member_no`,
       `MEMBER_TYPE` AS `member_type`,
       `PAYMENT_STATUS` AS `payment_status`,
       `PAYMENT_DESC` AS `payment_desc`,
       `CREATE_TIME` AS `create_time`,
       `UPDATE_TIME` AS `update_time`,
       `TRANSACTION_TYPE` AS `transaction_type`,
       `ALIAS_ORDER_ID` AS `alias_order_id`,
       `brand` AS `brand`
FROM `payment_order`;
