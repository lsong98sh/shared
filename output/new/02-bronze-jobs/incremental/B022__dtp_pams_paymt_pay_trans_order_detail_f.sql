-- ---------------------------------------------------------------------------
-- key      : B022
-- job      : dtp_pams_paymt_pay_trans_order_detail_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : bme.bronze_raw_payment_pay_trans_order_detail
-- source   : logical_db=payment  mysql_table=pay_trans_order_detail
-- columns  : 13
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `PAYMENT_NO` AS `payment_no`,
       `ORDER_NO` AS `order_no`,
       `TRANS_MONTH` AS `trans_month`,
       `PAYMENT_AMOUNT` AS `payment_amount`,
       `PAYMENT_CURRENCY` AS `payment_currency`,
       `PAYMENT_CHANNEL` AS `payment_channel`,
       `PAYMENT_TIME` AS `payment_time`,
       `CHANNEL_TXN_ID` AS `channel_txn_id`,
       `CHANNEL_TXN_TIME` AS `channel_txn_time`,
       `CHANNEL_STATUS` AS `channel_status`,
       `CREATE_TIME` AS `create_time`,
       `UPDATE_TIME` AS `update_time`
FROM `pay_trans_order_detail`;
