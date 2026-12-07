-- ---------------------------------------------------------------------------
-- key      : B003
-- job      : dtp_pams_agent_account_withdrawal_admin_fee
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_account_withdrawal_admin_fee
-- source   : logical_db=agent  mysql_table=account_withdrawal_admin_fee
-- columns  : 12
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `ACCOUNT_BOOK_FLOW_ID` AS `account_book_flow_id`,
       `ACCOUNT_BOOK_ID` AS `account_book_id`,
       `INVOICE_NO` AS `invoice_no`,
       `PERCENT_VALUE` AS `percent_value`,
       `PAY_METHOD` AS `pay_method`,
       `AMOUNT` AS `amount`,
       `BEF_GST_AMOUNT` AS `bef_gst_amount`,
       `GST_AMOUNT` AS `gst_amount`,
       `ACCOUNTING_DATE` AS `accounting_date`,
       `CREATE_TIME` AS `create_time`,
       `UPDATE_TIME` AS `update_time`
FROM `account_withdrawal_admin_fee`;
