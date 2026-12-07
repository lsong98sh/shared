-- ---------------------------------------------------------------------------
-- key      : B043
-- job      : dtp_pams_trans_trans_sub_order_product_fee_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_sub_order_product_fee
-- source   : logical_db=transaction  mysql_table=trans_sub_order_product_fee
-- columns  : 18
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `subs_order_prod_fee_id` AS `subs_order_prod_fee_id`,
       `sub_order_prod_id` AS `sub_order_prod_id`,
       `order_no` AS `order_no`,
       `sub_order_no` AS `sub_order_no`,
       `offer_id` AS `offer_id`,
       `product_no` AS `product_no`,
       `fee_type` AS `fee_type`,
       `fee_amount` AS `fee_amount`,
       `fee_currency` AS `fee_currency`,
       `fee_discount_rate` AS `fee_discount_rate`,
       `fee_discount_amount` AS `fee_discount_amount`,
       `tax_rate` AS `tax_rate`,
       `tax_amount` AS `tax_amount`,
       `trans_month` AS `trans_month`,
       `create_time` AS `create_time`,
       `fee_voucher_amount` AS `fee_voucher_amount`,
       `fee_net_amount` AS `fee_net_amount`,
       `voucher_code` AS `voucher_code`
FROM `trans_sub_order_product_fee`;
