-- ---------------------------------------------------------------------------
-- key      : B002
-- job      : dtp_pams_agent_account_book_flow_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_account_book_flow
-- source   : logical_db=agent  mysql_table=account_book_flow
-- columns  : 33
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ACCOUNT_BOOK_FLOW_ID` AS `account_book_flow_id`,
       `ACCOUNT_BOOK_ID` AS `account_book_id`,
       `ACCOUNT_BOOK_TYPE` AS `account_book_type`,
       `ACCOUNT_ID` AS `account_id`,
       `TRANSACTION_ID` AS `transaction_id`,
       `TRAN_TYPE` AS `tran_type`,
       `REFERENCE_NO` AS `reference_no`,
       `GALAXY_ORDER_NO` AS `galaxy_order_no`,
       `TA_REFERENCE_NO` AS `ta_reference_no`,
       `PRE_BALANCE` AS `pre_balance`,
       `CUR_BALANCE` AS `cur_balance`,
       `CHARGE` AS `charge`,
       `FLOW` AS `flow`,
       `GST_AMOUNT` AS `gst_amount`,
       `BEF_GST_AMOUNT` AS `bef_gst_amount`,
       `TAX_RATIO` AS `tax_ratio`,
       `INVOICE_NO` AS `invoice_no`,
       `SOURCE_TRANSACTION_ID` AS `source_transaction_id`,
       `SOURCE_TRANSACTION_TIME` AS `source_transaction_time`,
       `SOURCE_TRANSACTION_DESC` AS `source_transaction_desc`,
       `SOURCE_SYSTEM` AS `source_system`,
       `REMARK` AS `remark`,
       `STATUS` AS `status`,
       `STATUS_TIME` AS `status_time`,
       `CREATE_TIME` AS `create_time`,
       `UPDATE_TIME` AS `update_time`,
       `CREATOR` AS `creator`,
       `UPDATER` AS `updater`,
       `SOURCE_INVOICE_NO` AS `source_invoice_no`,
       `SOURCE_ACCOUNT_BOOK_ID` AS `source_account_book_id`,
       `hana_customer_no` AS `hana_customer_no`,
       `sap_source_account_book_id` AS `sap_source_account_book_id`,
       `finance_system` AS `finance_system`
FROM `account_book_flow`;
