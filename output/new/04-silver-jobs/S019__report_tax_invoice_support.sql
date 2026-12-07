-- ---------------------------------------------------------------------------
-- key      : S019
-- job      : report_tax_invoice_support
-- layer    : silver
-- variant  : new
-- target(s): parms.silver_job_sit_report_tax_invoice_support
-- baseline : dataworks-new/_parse/code/report_tax_invoice_support.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'pipes': 1, 'decode': 0, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 2, 'datefunc': 0, 'trunc': 0, 'star': 0}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_report_tax_invoice_support: 33 列 1:1
CREATE OR REPLACE TABLE parms.silver_job_sit_report_tax_invoice_support USING DELTA AS
select
  a.type AS `type`,
  customer_name AS `customer_name`,
  customer_group AS `customer_group`,
  customer_group_name AS `customer_group_name`,
  category_type AS `category_type`,
  category_name AS `category_name`,
  people_soft_customer_id AS `people_soft_customer_id`,
  pams_customer_id AS `pams_customer_id`,
  galaxy_customer_id AS `galaxy_customer_id`,
  invoice_date AS `invoice_date`,
  invoice_number AS `invoice_number`,
  item_description AS `item_description`,
  gst_code AS `gst_code`,
  invoice_amount_exc_gst AS `invoice_amount_exc_gst`,
  gst_amount AS `gst_amount`,
  invoice_amount_inc_gst AS `invoice_amount_inc_gst`,
  payment_date AS `payment_date`,
  payment_month AS `payment_month`,
  payment_type AS `payment_type`,
  payment_id AS `payment_id`,
  payment_reference_id AS `payment_reference_id`,
  main_ta_id AS `main_ta_id`,
  create_time AS `create_time`,
  update_time AS `update_time`,
  incentive_amount_exc_gst AS `incentive_amount_exc_gst`,
  incentive_gst_amount AS `incentive_gst_amount`,
  incentive_amount_inc_gst AS `incentive_amount_inc_gst`,
  account_book_flow_id AS `account_book_flow_id`,
  tax_invoice_number AS `tax_invoice_number`,
  admin_fee AS `admin_fee`,
  admin_fee_before_gst AS `admin_fee_before_gst`,
  admin_fee_gst_amount AS `admin_fee_gst_amount`,
  'PSFT' AS `source_system`
from parms.gold_report_bmereport_report_tax_invoice a
where exists (select 1
              from parms.bronze_raw_agent_agent_buyer_created_tax_invoice b
              where a.invoice_number = b.filename
                and b.type = 'redress' )
  and coalesce(a.source_system, 'PSFT') = 'PSFT' 
union all
select
  a.type AS `type`,
  customer_name AS `customer_name`,
  customer_group AS `customer_group`,
  customer_group_name AS `customer_group_name`,
  category_type AS `category_type`,
  category_name AS `category_name`,
  people_soft_customer_id AS `people_soft_customer_id`,
  pams_customer_id AS `pams_customer_id`,
  galaxy_customer_id AS `galaxy_customer_id`,
  b.invoice_date AS `invoice_date`,
  c.filename AS `invoice_number`,
  concat('Reversal for ', a.invoice_number) AS `item_description`,
  gst_code AS `gst_code`,
  invoice_amount_exc_gst * -1 AS `invoice_amount_exc_gst`,
  gst_amount * -1 AS `gst_amount`,
  invoice_amount_inc_gst * -1 AS `invoice_amount_inc_gst`,
  payment_date AS `payment_date`,
  payment_month AS `payment_month`,
  payment_type AS `payment_type`,
  payment_id AS `payment_id`,
  payment_reference_id AS `payment_reference_id`,
  main_ta_id AS `main_ta_id`,
  create_time AS `create_time`,
  update_time AS `update_time`,
  incentive_amount_exc_gst * -1 AS `incentive_amount_exc_gst`,
  incentive_gst_amount * -1 AS `incentive_gst_amount`,
  incentive_amount_inc_gst * -1 AS `incentive_amount_inc_gst`,
  account_book_flow_id AS `account_book_flow_id`,
  tax_invoice_number AS `tax_invoice_number`,
  admin_fee AS `admin_fee`,
  admin_fee_before_gst AS `admin_fee_before_gst`,
  admin_fee_gst_amount AS `admin_fee_gst_amount`,
  'PSFT' AS `source_system`
from parms.gold_report_bmereport_report_tax_invoice a
         join
     parms.bronze_raw_agent_agent_buyer_created_tax_invoice b
     on a.invoice_number = b.filename
         and b.type = 'redress' join
     parms.bronze_raw_agent_agent_buyer_created_tax_invoice c
     on a.invoice_number = c.relation_no
         and c.type = 'rollback' where coalesce(a.source_system, 'PSFT') = 'PSFT';
