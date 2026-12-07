-- ---------------------------------------------------------------------------
-- key      : B018
-- job      : dtp_pams_agent_agent_ta_company_info_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_ta_company_info
-- source   : logical_db=agent  mysql_table=agent_ta_company_info
-- columns  : 29
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `ta_id` AS `ta_id`,
       `company_name` AS `company_name`,
       `registration_no` AS `registration_no`,
       `organization_role` AS `organization_role`,
       `incorporation_date` AS `incorporation_date`,
       `country` AS `country`,
       `city` AS `city`,
       `address` AS `address`,
       `postal_code` AS `postal_code`,
       `travel_agent_no` AS `travel_agent_no`,
       `gst_reg_no` AS `gst_reg_no`,
       `gst_effective_date` AS `gst_effective_date`,
       `category` AS `category`,
       `customer_group` AS `customer_group`,
       `market` AS `market`,
       `sales_person` AS `sales_person`,
       `effective_date` AS `effective_date`,
       `end_date` AS `end_date`,
       `settlement_cycle` AS `settlement_cycle`,
       `settlement_value` AS `settlement_value`,
       `apply_ar_account` AS `apply_ar_account`,
       `create_time` AS `create_time`,
       `update_time` AS `update_time`,
       `galaxy_customer_id` AS `galaxy_customer_id`,
       `remark` AS `remark`,
       `SALES_PRODUCT` AS `sales_product`,
       `notification_ids` AS `notification_ids`,
       `action_by` AS `action_by`
FROM `agent_ta_company_info`;
