-- ---------------------------------------------------------------------------
-- key      : S012
-- job      : pams_generate_acctbookflow_fct_tables_1.2
-- layer    : silver
-- target   : parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date
-- columns  : 63  (由该条 SQL 的输出别名解析)
-- inferred : 44/63 列类型可从源表推出，其余标 TODO
-- 注意     : 实际建表由 04-silver-jobs 的 CREATE OR REPLACE ... AS SELECT 完成，
--            类型由引擎推断；本脚本用于评审与预建，类型仅供参照。
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date (
  `account_book_flow_id` BIGINT COMMENT '',
  `account_book_type` STRING COMMENT '',
  `transaction_id` STRING COMMENT '',
  `tran_type` STRING COMMENT '',
  `galaxy_order_no` STRING COMMENT '',
  `ta_reference_no` STRING COMMENT '',
  `pre_balance` DECIMAL(23,2) COMMENT '',
  _col_unknown STRING COMMENT 'TODO 表达式无别名',
  `charge` DECIMAL(23,2) COMMENT '',
  `bef_gst_amount` DECIMAL(23,2) COMMENT '',
  `gst_amount` DECIMAL(20,2) COMMENT '',
  `invoice_no` STRING COMMENT '',
  `source_transaction_time` TIMESTAMP COMMENT '',
  `source_transaction_desc` STRING COMMENT '',
  `status` STRING COMMENT '',
  _col_unknown STRING COMMENT 'TODO 表达式无别名',
  `create_time` TIMESTAMP COMMENT '',
  `source_invoice_no` STRING COMMENT '',
  `ta_id` BIGINT COMMENT '',
  `peoplesoft_ar_account_id` STRING COMMENT '',
  `ar_fixed_threshold` STRING COMMENT '',
  `ewallet_fixed_threshold` STRING COMMENT '',
  `credit_limit` DECIMAL(20,2) COMMENT '',
  `currency` STRING COMMENT '',
  `peoplesoft_ewallet_id` STRING COMMENT '',
  `galaxy_ar_credit` STRING COMMENT '',
  `galaxy_ewallet` STRING COMMENT '',
  `company_name` STRING COMMENT '',
  `customer_group` STRING COMMENT '',
  `category` STRING COMMENT '',
  `galaxy_customer_id` STRING COMMENT '',
  `trans_channel` STRING COMMENT '',
  `payment_mode` STRING COMMENT '',
  `external_order_no` STRING COMMENT '',
  _col_unknown STRING COMMENT 'TODO 表达式无别名',
  `dict_name_category` STRING COMMENT 'TODO 类型待确认',
  `dict_name_customergroup` STRING COMMENT 'TODO 类型待确认',
  `trans_order_fee_create_time` STRING COMMENT 'TODO 类型待确认',
  `order_no` STRING COMMENT '',
  `fee_amount` DECIMAL(8,2) COMMENT '',
  `tax_amount` DECIMAL(8,2) COMMENT '',
  `fee_net_amount` DECIMAL(8,2) COMMENT '',
  `commission_fee_amount` DECIMAL(13,2) COMMENT '',
  `commission_tax_amount` DECIMAL(13,2) COMMENT '',
  `mpgs_order_id` STRING COMMENT '',
  `agent_commission_order_count` STRING COMMENT 'TODO 类型待确认',
  `card_type` STRING COMMENT '',
  `filename` STRING COMMENT '',
  `topup_mpgs_order_id` STRING COMMENT 'TODO 类型待确认',
  `rwsreferenceno` STRING COMMENT 'TODO 类型待确认',
  `refund_rwsreferenceno` STRING COMMENT 'TODO 类型待确认',
  `order_source_channel` STRING COMMENT 'TODO 类型待确认',
  `reference_no` STRING COMMENT '',
  `fixed_com_flag` STRING COMMENT 'TODO 类型待确认',
  `commission_flag` STRING COMMENT 'TODO 类型待确认',
  `tax_invoice_or_credit_note_no` STRING COMMENT '',
  `tax_invoice_or_credit_note_date` TIMESTAMP COMMENT '',
  `redressbcinpcc` STRING COMMENT 'TODO 类型待确认',
  `partnersinvoiceno` STRING COMMENT 'TODO 类型待确认',
  `admin_fee_invoice_no` STRING COMMENT 'TODO 类型待确认',
  `admin_fee` STRING COMMENT 'TODO 类型待确认',
  `admin_fee_before_gst` STRING COMMENT 'TODO 类型待确认',
  `admin_fee_gst_amount` STRING COMMENT 'TODO 类型待确认'

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
