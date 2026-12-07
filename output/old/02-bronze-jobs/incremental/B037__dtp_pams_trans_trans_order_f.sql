-- ---------------------------------------------------------------------------
-- key      : B037
-- job      : dtp_pams_trans_trans_order_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_order
-- source   : logical_db=transaction  mysql_table=trans_order
-- columns  : 37
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `order_no` AS `order_no`,
       `trans_type` AS `trans_type`,
       `trans_tpl_id` AS `trans_tpl_id`,
       `trans_channel` AS `trans_channel`,
       `trans_status` AS `trans_status`,
       `status_desc` AS `status_desc`,
       `trans_time` AS `trans_time`,
       `trans_fee` AS `trans_fee`,
       `revise_time` AS `revise_time`,
       `cancel_time` AS `cancel_time`,
       `payment_no` AS `payment_no`,
       `payment_time` AS `payment_time`,
       `trans_month` AS `trans_month`,
       `create_time` AS `create_time`,
       `comments` AS `comments`,
       `TRANS_VOUCHER_FEE` AS `trans_voucher_fee`,
       `TRANS_NET_FEE` AS `trans_net_fee`,
       `TRANS_VOUCHER_CODE` AS `trans_voucher_code`,
       `voucher_denomination` AS `voucher_denomination`,
       `order_language` AS `order_language`,
       `sub_trans_status` AS `sub_trans_status`,
       `payment_mode` AS `payment_mode`,
       `relation_order_no` AS `relation_order_no`,
       `update_time` AS `update_time`,
       `relation` AS `relation`,
       `activity_id` AS `activity_id`,
       `CANCEL_CODE` AS `cancel_code`,
       `MODIFY_TIME` AS `modify_time`,
       `CREATE_BY` AS `create_by`,
       `UPDATE_BY` AS `update_by`,
       `external_order_no` AS `external_order_no`,
       `payment_link` AS `payment_link`,
       `payment_card_type` AS `payment_card_type`,
       `approve_by` AS `approve_by`,
       `promo_code` AS `promo_code`,
       `discount_amount` AS `discount_amount`,
       `is_gaming` AS `is_gaming`
FROM `trans_order`;
