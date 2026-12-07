-- ---------------------------------------------------------------------------
-- key      : B035
-- job      : dtp_pams_trans_trans_order_customer_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : bme.bronze_raw_transaction_trans_order_customer
-- source   : logical_db=transaction  mysql_table=trans_order_customer
-- columns  : 36
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `order_cust_id` AS `order_cust_id`,
       `order_no` AS `order_no`,
       `sub_order_product_id` AS `sub_order_product_id`,
       `customer_order` AS `customer_order`,
       `customer_type` AS `customer_type`,
       `customer_id` AS `customer_id`,
       `first_name` AS `first_name`,
       `last_name` AS `last_name`,
       `phone_no` AS `phone_no`,
       `email` AS `email`,
       `address` AS `address`,
       `birth` AS `birth`,
       `gender` AS `gender`,
       `nationality` AS `nationality`,
       `state` AS `state`,
       `city` AS `city`,
       `zip` AS `zip`,
       `identification_no` AS `identification_no`,
       `identification_type` AS `identification_type`,
       `trans_month` AS `trans_month`,
       `create_time` AS `create_time`,
       `member_no` AS `member_no`,
       `member_type` AS `member_type`,
       `IS_ENCRYPTION` AS `is_encryption`,
       `country_code` AS `country_code`,
       `ta_id` AS `ta_id`,
       `ta_name` AS `ta_name`,
       `company_name` AS `company_name`,
       `account_id` AS `account_id`,
       `main_ta_id` AS `main_ta_id`,
       `WHEEL_CHAIR` AS `wheel_chair`,
       `main_ta_name` AS `main_ta_name`,
       `ng_id` AS `ng_id`,
       `additional_ng_id` AS `additional_ng_id`,
       `additional_ng_id_type` AS `additional_ng_id_type`,
       `membership_level` AS `membership_level`
FROM `trans_order_customer`;
