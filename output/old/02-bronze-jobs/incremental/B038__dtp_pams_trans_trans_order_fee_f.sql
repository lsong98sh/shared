-- ---------------------------------------------------------------------------
-- key      : B038
-- job      : dtp_pams_trans_trans_order_fee_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_order_fee
-- source   : logical_db=transaction  mysql_table=trans_order_fee
-- columns  : 11
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `order_fee_id` AS `order_fee_id`,
       `order_no` AS `order_no`,
       `sub_order_no` AS `sub_order_no`,
       `fee_type` AS `fee_type`,
       `fee_amount` AS `fee_amount`,
       `create_time` AS `create_time`,
       `trans_month` AS `trans_month`,
       `fee_voucher_amount` AS `fee_voucher_amount`,
       `fee_net_amount` AS `fee_net_amount`,
       `voucher_code` AS `voucher_code`,
       `sub_order_type` AS `sub_order_type`
FROM `trans_order_fee`;
