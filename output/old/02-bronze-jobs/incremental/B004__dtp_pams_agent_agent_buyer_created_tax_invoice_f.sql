-- ---------------------------------------------------------------------------
-- key      : B004
-- job      : dtp_pams_agent_agent_buyer_created_tax_invoice_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_buyer_created_tax_invoice
-- source   : logical_db=agent  mysql_table=agent_buyer_created_tax_invoice
-- columns  : 24
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `id` AS `id`,
       `filename` AS `filename`,
       `invoice_date` AS `invoice_date`,
       `ta_id` AS `ta_id`,
       `ta_name` AS `ta_name`,
       `account_id` AS `account_id`,
       `account_book_id` AS `account_book_id`,
       `creator_id` AS `creator_id`,
       `creator_name` AS `creator_name`,
       `created_time` AS `created_time`,
       `updater_id` AS `updater_id`,
       `updater_name` AS `updater_name`,
       `updated_time` AS `updated_time`,
       `transaction_date_from` AS `transaction_date_from`,
       `transaction_date_to` AS `transaction_date_to`,
       `status` AS `status`,
       `type` AS `type`,
       `relation_no` AS `relation_no`,
       `agent_code` AS `agent_code`,
       `invoice_fee_amount` AS `invoice_fee_amount`,
       `gst_rate` AS `gst_rate`,
       `source_system` AS `source_system`,
       `commission_invoice_no` AS `commission_invoice_no`,
       `fliptopup_invoice_no` AS `fliptopup_invoice_no`
FROM `agent_buyer_created_tax_invoice`;
