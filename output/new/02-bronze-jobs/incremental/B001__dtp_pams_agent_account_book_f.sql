-- ---------------------------------------------------------------------------
-- key      : B001
-- job      : dtp_pams_agent_account_book_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : parms.bronze_raw_agent_account_book
-- source   : logical_db=agent  mysql_table=account_book
-- columns  : 19
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ACCOUNT_BOOK_ID` AS `account_book_id`,
       `ACCOUNT_ID` AS `account_id`,
       `ACCOUNT_BOOK_TYPE` AS `account_book_type`,
       `EXPIRE_DATE` AS `expire_date`,
       `SOURCE_ACCOUNT_BOOK_ID` AS `source_account_book_id`,
       `hana_customer_no` AS `hana_customer_no`,
       `SOURCE_SYSTEM` AS `source_system`,
       `BALANCE` AS `balance`,
       `STATUS` AS `status`,
       `STATUS_TIME` AS `status_time`,
       `CREATE_TIME` AS `create_time`,
       `UPDATE_TIME` AS `update_time`,
       `CREATOR` AS `creator`,
       `UPDATER` AS `updater`,
       `REMARK` AS `remark`,
       `sap_source_account_book_id` AS `sap_source_account_book_id`,
       `pending_withdrawal` AS `pending_withdrawal`,
       `ar_credit_initialized` AS `ar_credit_initialized`,
       `sap_ar_credit_replay_start` AS `sap_ar_credit_replay_start`
FROM `account_book`;
