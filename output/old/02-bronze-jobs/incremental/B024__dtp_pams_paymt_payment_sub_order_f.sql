-- ---------------------------------------------------------------------------
-- key      : B024
-- job      : dtp_pams_paymt_payment_sub_order_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_payment_payment_sub_order
-- source   : logical_db=payment  mysql_table=payment_sub_order
-- columns  : 20
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `PAYMENT_ORDER_ID` AS `payment_order_id`,
       `EXTERNAL_SUB_ORDER_NO` AS `external_sub_order_no`,
       `MONTH` AS `month`,
       `PAYMENT_TYPE` AS `payment_type`,
       `PAYMENT_SUB_TYPE` AS `payment_sub_type`,
       `PAYMENT_GATEWAY_ID` AS `payment_gateway_id`,
       `PAYMENT_AMOUNT` AS `payment_amount`,
       `PAYMENT_CURRENCY` AS `payment_currency`,
       `PAYMENT_TIME` AS `payment_time`,
       `PAYMENT_STATUS` AS `payment_status`,
       `CHANNEL_TXN_ID` AS `channel_txn_id`,
       `CHANNEL_TXN_TIME` AS `channel_txn_time`,
       `ERROR_CODE` AS `error_code`,
       `ERROR_MSG` AS `error_msg`,
       `CREATE_TIME` AS `create_time`,
       `UPDATE_TIME` AS `update_time`,
       `PAYMENT_CHANNEL` AS `payment_channel`,
       `ORDER_TYPE` AS `order_type`,
       `ORDER_NAME` AS `order_name`
FROM `payment_sub_order`;
