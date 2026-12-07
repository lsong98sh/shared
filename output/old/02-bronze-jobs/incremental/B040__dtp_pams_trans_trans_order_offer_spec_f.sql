-- ---------------------------------------------------------------------------
-- key      : B040
-- job      : dtp_pams_trans_trans_order_offer_spec_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_order_offer_spec
-- source   : logical_db=transaction  mysql_table=trans_order_offer_spec
-- columns  : 8
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `order_offer_spec_id` AS `order_offer_spec_id`,
       `offer_id` AS `offer_id`,
       `order_no` AS `order_no`,
       `sub_order_no` AS `sub_order_no`,
       `spec_name` AS `spec_name`,
       `spec_value` AS `spec_value`,
       `trans_month` AS `trans_month`,
       `create_time` AS `create_time`
FROM `trans_order_offer_spec`;
