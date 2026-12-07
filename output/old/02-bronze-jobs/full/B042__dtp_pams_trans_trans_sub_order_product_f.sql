-- ---------------------------------------------------------------------------
-- key      : B042
-- job      : dtp_pams_trans_trans_sub_order_product_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_sub_order_product
-- source   : logical_db=transaction  mysql_table=trans_sub_order_product
-- columns  : 22
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `sub_order_prod_id` AS `sub_order_prod_id`,
       `parent_sub_order_prod_id` AS `parent_sub_order_prod_id`,
       `offer_id` AS `offer_id`,
       `order_no` AS `order_no`,
       `sub_order_no` AS `sub_order_no`,
       `offer_type` AS `offer_type`,
       `offer_no` AS `offer_no`,
       `product_no` AS `product_no`,
       `product_type` AS `product_type`,
       `product_name` AS `product_name`,
       `product_qty` AS `product_qty`,
       `product_chanel` AS `product_chanel`,
       `product_basic_price` AS `product_basic_price`,
       `origin_price` AS `origin_price`,
       `trans_month` AS `trans_month`,
       `inure_time` AS `inure_time`,
       `comment` AS `comment`,
       `expire_time` AS `expire_time`,
       `create_time` AS `create_time`,
       `product_mark` AS `product_mark`,
       `discount_amount` AS `discount_amount`,
       `point_amount` AS `point_amount`
FROM `trans_sub_order_product`;
