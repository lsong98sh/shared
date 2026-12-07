-- ---------------------------------------------------------------------------
-- layer    : silver (reference)
-- target   : parms.silver_job_sit_report_detail_transaction_support
-- readers  : S025
-- source   : rws_ods_prd.report_detail_transaction_support（37 列 + ds）
-- seed     : 从 rws_ods_prd 导出 CSV 后一次性灌入
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_report_detail_transaction_support (
  `transaction_date` STRING,
  `transaction_month` BIGINT,
  `invoice_date` STRING,
  `transaction_type` STRING,
  `category_type` STRING,
  `category_name` STRING,
  `customer_group` STRING,
  `customer_group_name` STRING,
  `customer_name` STRING,
  `people_soft_customer_id` STRING,
  `pams_customer_id` STRING,
  `galaxy_customer_id` STRING,
  `invoice_no` STRING,
  `pams_order_no` STRING,
  `invoice_amount_exc_gst` DOUBLE,
  `gst_amount` DOUBLE,
  `invoice_amount_inc_gst` DOUBLE,
  `currency` STRING,
  `ta_reference_no` STRING,
  `fixed_comm_exc_gst` DOUBLE,
  `fixed_comm_inc_gst` DOUBLE,
  `fixed_comm_gst_amount` DOUBLE,
  `payment_reference_id` STRING,
  `main_ta_id` STRING,
  `create_time` STRING,
  `update_time` STRING,
  `commission_discounted_name` STRING,
  `cc_type` STRING,
  `bci_pcc_no` STRING,
  `payment_mode` STRING,
  `account_book_flow_id` BIGINT,
  `tax_invoice_or_credit_note_no` STRING,
  `ccp` STRING,
  `tax_invoice_number` STRING,
  `admin_fee` DOUBLE,
  `admin_fee_before_gst` DOUBLE,
  `admin_fee_gst_amount` DOUBLE

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
