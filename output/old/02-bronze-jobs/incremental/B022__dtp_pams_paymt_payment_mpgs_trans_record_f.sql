-- ---------------------------------------------------------------------------
-- key      : B022
-- job      : dtp_pams_paymt_payment_mpgs_trans_record_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_payment_payment_mpgs_trans_record
-- source   : logical_db=payment  mysql_table=payment_mpgs_trans_record
-- columns  : 12
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `PAYMENT_ORDER_ID` AS `payment_order_id`,
       `PAYMENT_SUB_ORDER_ID` AS `payment_sub_order_id`,
       `MPGS_ORDER_ID` AS `mpgs_order_id`,
       `TRANSACTION_ID` AS `transaction_id`,
       `TRANSACTION_TYPE` AS `transaction_type`,
       `PAYMENT_GATEWAY_ID` AS `payment_gateway_id`,
       `MONTH` AS `month`,
       `CREATE_TIME` AS `create_time`,
       `RESULT` AS `result`,
       `AMOUNT` AS `amount`,
       `CURRENCY` AS `currency`
FROM `payment_mpgs_trans_record`;
