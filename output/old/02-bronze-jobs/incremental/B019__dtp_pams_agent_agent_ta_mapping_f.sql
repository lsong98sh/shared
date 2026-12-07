-- ---------------------------------------------------------------------------
-- key      : B019
-- job      : dtp_pams_agent_agent_ta_mapping_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_ta_mapping
-- source   : logical_db=agent  mysql_table=agent_ta_mapping
-- columns  : 32
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `ta_id` AS `ta_id`,
       `account_id` AS `account_id`,
       `opera_ewallet` AS `opera_ewallet`,
       `opera_ar_credit` AS `opera_ar_credit`,
       `galaxy_ewallet` AS `galaxy_ewallet`,
       `galaxy_ar_credit` AS `galaxy_ar_credit`,
       `snapp_ewallet` AS `snapp_ewallet`,
       `snapp_ar_credit` AS `snapp_ar_credit`,
       `peoplesoft_ewallet_id` AS `peoplesoft_ewallet_id`,
       `hana_customer_no` AS `hana_customer_no`,
       `peoplesoft_ar_account_id` AS `peoplesoft_ar_account_id`,
       `ar_account_commencement_date` AS `ar_account_commencement_date`,
       `ar_account_end_date` AS `ar_account_end_date`,
       `ar_fixed_threshold` AS `ar_fixed_threshold`,
       `security_deposit_amount` AS `security_deposit_amount`,
       `ewallet_fixed_threshold` AS `ewallet_fixed_threshold`,
       `guarantee_amount` AS `guarantee_amount`,
       `guarantee_expiry_date` AS `guarantee_expiry_date`,
       `currency` AS `currency`,
       `credit_term` AS `credit_term`,
       `credit_limit` AS `credit_limit`,
       `sales_model` AS `sales_model`,
       `product` AS `product`,
       `create_time` AS `create_time`,
       `update_time` AS `update_time`,
       `status` AS `status`,
       `control_flag` AS `control_flag`,
       `ewallet_type` AS `ewallet_type`,
       `ar_credit_type` AS `ar_credit_type`,
       `sap_ewallet_id` AS `sap_ewallet_id`,
       `sap_ar_account_id` AS `sap_ar_account_id`
FROM `agent_ta_mapping`;
