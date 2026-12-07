-- ---------------------------------------------------------------------------
-- key      : B039
-- job      : dtp_pams_trans_trans_order_offer_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_order_offer
-- source   : logical_db=transaction  mysql_table=trans_order_offer
-- columns  : 12
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `offer_id` AS `offer_id`,
       `order_no` AS `order_no`,
       `offer_type` AS `offer_type`,
       `offer_no` AS `offer_no`,
       `offer_name` AS `offer_name`,
       `offer_qty` AS `offer_qty`,
       `offer_basic_price` AS `offer_basic_price`,
       `trans_month` AS `trans_month`,
       `create_time` AS `create_time`,
       `price_rule_id` AS `price_rule_id`,
       `offer_mark` AS `offer_mark`,
       `offer_group` AS `offer_group`
FROM `trans_order_offer`;
