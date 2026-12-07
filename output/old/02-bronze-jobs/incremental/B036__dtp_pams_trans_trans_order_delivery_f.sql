-- ---------------------------------------------------------------------------
-- key      : B036
-- job      : dtp_pams_trans_trans_order_delivery_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_order_delivery
-- source   : logical_db=transaction  mysql_table=trans_order_delivery
-- columns  : 20
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `id` AS `id`,
       `order_no` AS `order_no`,
       `offer_id` AS `offer_id`,
       `trans_month` AS `trans_month`,
       `delivery_mode` AS `delivery_mode`,
       `collection_date` AS `collection_date`,
       `country` AS `country`,
       `reference_no` AS `reference_no`,
       `first_name` AS `first_name`,
       `last_name` AS `last_name`,
       `contact_no` AS `contact_no`,
       `coba_plu` AS `coba_plu`,
       `delivery_unit_amount` AS `delivery_unit_amount`,
       `delivery_count` AS `delivery_count`,
       `delivery_total_amount` AS `delivery_total_amount`,
       `delivery_order_no` AS `delivery_order_no`,
       `create_time` AS `create_time`,
       `update_time` AS `update_time`,
       `email` AS `email`,
       `gst` AS `gst`
FROM `trans_order_delivery`;
