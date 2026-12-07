-- ---------------------------------------------------------------------------
-- key      : B044
-- job      : dtp_pams_trans_trans_sub_order_product_spec_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_sub_order_product_spec
-- source   : logical_db=transaction  mysql_table=trans_sub_order_product_spec
-- columns  : 9
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `sub_order_prod_spec_id` AS `sub_order_prod_spec_id`,
       `sub_order_prod_id` AS `sub_order_prod_id`,
       `order_no` AS `order_no`,
       `sub_order_no` AS `sub_order_no`,
       `product_no` AS `product_no`,
       `spec_name` AS `spec_name`,
       `spec_value` AS `spec_value`,
       `trans_month` AS `trans_month`,
       `create_time` AS `create_time`
FROM `trans_sub_order_product_spec`;
