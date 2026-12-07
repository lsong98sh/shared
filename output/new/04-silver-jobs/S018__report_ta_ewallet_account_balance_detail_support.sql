-- ---------------------------------------------------------------------------
-- key      : S018
-- job      : report_ta_ewallet_account_balance_detail_support
-- layer    : silver
-- variant  : new
-- target(s): parms.silver_job_sit_report_ta_ewallet_account_balance_detail_support
-- baseline : dataworks-new/_parse/code/report_ta_ewallet_account_balance_detail_support.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'pipes': 1, 'decode': 0, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 2, 'datefunc': 0, 'trunc': 0, 'star': 0}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_report_ta_ewallet_account_balance_detail_support: 35 列 1:1
CREATE OR REPLACE TABLE parms.silver_job_sit_report_ta_ewallet_account_balance_detail_support USING DELTA AS
select
  transaction_date AS `transaction_date`,
  transaction_month AS `transaction_month`,
  customer_name AS `customer_name`,
  customer_group AS `customer_group`,
  customer_group_name AS `customer_group_name`,
  category_type AS `category_type`,
  category_name AS `category_name`,
  people_soft_customer_id AS `people_soft_customer_id`,
  pams_customer_id AS `pams_customer_id`,
  galaxy_customer_id AS `galaxy_customer_id`,
  transaction_type AS `transaction_type`,
  invoice_date AS `invoice_date`,
  invoice_number AS `invoice_number`,
  pams_order_no AS `pams_order_no`,
  GALAXY_ORDER_NO AS `galaxy_order_no`,
  invoice_amount_exc_gst AS `invoice_amount_exc_gst`,
  invoice_gst_amount AS `invoice_gst_amount`,
  invoice_amount_inc_gst AS `invoice_amount_inc_gst`,
  ta_reference_no AS `ta_reference_no`,
  main_ta_id AS `main_ta_id`,
  create_time AS `create_time`,
  update_time AS `update_time`,
  commission_amount_exc_gst AS `commission_amount_exc_gst`,
  commission_gst_amount AS `commission_gst_amount`,
  commission_amount_inc_gst AS `commission_amount_inc_gst`,
  closing_balance AS `closing_balance`,
  threshold AS `threshold`,
  opening_balance AS `opening_balance`,
  account_book_flow_id AS `account_book_flow_id`,
  tax_invoice_or_credit_note_no AS `tax_invoice_or_credit_note_no`,
  tax_invoice_number AS `tax_invoice_number`,
  admin_fee AS `admin_fee`,
  admin_fee_before_gst AS `admin_fee_before_gst`,
  admin_fee_gst_amount AS `admin_fee_gst_amount`,
  'PSFT' AS `source_system`
from parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail a
where exists (select 1
              from parms.bronze_raw_agent_agent_buyer_created_tax_invoice b
              where a.invoice_number = b.filename
                and b.type = 'redress' )
  and a.invoice_number not like 'PCC%'
  and coalesce(a.source_system, 'PSFT') = 'PSFT' 
union all
select
  b.invoice_date AS `transaction_date`,
  transaction_month AS `transaction_month`,
  customer_name AS `customer_name`,
  customer_group AS `customer_group`,
  customer_group_name AS `customer_group_name`,
  category_type AS `category_type`,
  category_name AS `category_name`,
  people_soft_customer_id AS `people_soft_customer_id`,
  pams_customer_id AS `pams_customer_id`,
  galaxy_customer_id AS `galaxy_customer_id`,
  transaction_type AS `transaction_type`,
  b.invoice_date AS `invoice_date`,
  c.filename AS `invoice_number`,
  pams_order_no AS `pams_order_no`,
  GALAXY_ORDER_NO AS `galaxy_order_no`,
  invoice_amount_exc_gst * -1 AS `invoice_amount_exc_gst`,
  invoice_gst_amount * -1 AS `invoice_gst_amount`,
  invoice_amount_inc_gst * -1 AS `invoice_amount_inc_gst`,
  ta_reference_no AS `ta_reference_no`,
  main_ta_id AS `main_ta_id`,
  create_time AS `create_time`,
  update_time AS `update_time`,
  commission_amount_exc_gst * -1 AS `commission_amount_exc_gst`,
  commission_gst_amount * -1 AS `commission_gst_amount`,
  commission_amount_inc_gst * -1 AS `commission_amount_inc_gst`,
  closing_balance AS `closing_balance`,
  threshold AS `threshold`,
  opening_balance AS `opening_balance`,
  account_book_flow_id AS `account_book_flow_id`,
  concat(tax_invoice_or_credit_note_no, 'R') AS `tax_invoice_or_credit_note_no`,
  tax_invoice_number AS `tax_invoice_number`,
  admin_fee AS `admin_fee`,
  admin_fee_before_gst AS `admin_fee_before_gst`,
  admin_fee_gst_amount AS `admin_fee_gst_amount`,
  'PSFT' AS `source_system`
from parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail a
         join
     parms.bronze_raw_agent_agent_buyer_created_tax_invoice b
     on a.invoice_number = b.filename
         and b.type = 'redress' join
     parms.bronze_raw_agent_agent_buyer_created_tax_invoice c
     on a.invoice_number = c.relation_no
         and c.type = 'rollback' where a.invoice_number not like 'PCC%'
  and coalesce(a.source_system, 'PSFT') = 'PSFT';
