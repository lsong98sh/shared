-- ---------------------------------------------------------------------------
-- key      : B021
-- job      : dtp_pams_paymt_payment_gateway_config_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_payment_payment_gateway_config
-- source   : logical_db=payment  mysql_table=payment_gateway_config
-- columns  : 12
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `CARD_TYPE` AS `card_type`,
       `MERCHANT_ID` AS `merchant_id`,
       `PAYMENT_GATEWAY` AS `payment_gateway`,
       `STATUS` AS `status`,
       `CREATE_TIME` AS `create_time`,
       `UPDATE_TIME` AS `update_time`,
       `SOURCE` AS `source`,
       `ENABLE_3DS` AS `enable_3ds`,
       `ACTION` AS `action`,
       `SUPPRESS_TICKETS` AS `suppress_tickets`,
       `REMARK` AS `remark`
FROM `payment_gateway_config`;
