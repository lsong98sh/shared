-- ---------------------------------------------------------------------------
-- key      : S027
-- job      : pams_reports_fixed_commission_3.1
-- layer    : gold
-- variant  : legacy
-- target(s): parms.silver_job_sit_dws_sales_incentive_report, parms.silver_job_sit_dws_attendance_incentive_report_p, parms.gold_report_bmereport_report_fixed_commission, parms.gold_report_bmereport_report_fixed_commission_ta
-- baseline : toolkit/_baseline/prd_dataworks/pams_reports_fixed_commission_3.1.sql
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'pipes': 1, 'decode': 9, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 24, 'datefunc': 50, 'trunc': 0, 'star': 0}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_dws_sales_incentive_report: 38 列 1:1; silver_job_sit_dws_attendance_incentive_report_p: 49 列 1:1; gold_report_bmereport_report_fixed_commission: 68->69 补 id; gold_report_bmereport_report_fixed_commission_ta: 列数不匹配 n=43 契约=45(期望 44)，跳过
CREATE OR REPLACE TABLE parms.silver_job_sit_dws_sales_incentive_report USING DELTA AS
select
  case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end AS `source`,
  a.country AS `country_of_residence`,
  a.market AS `ta_market`,
  a.DICT_NAME_ta_market_name AS `ta_market_name`,
  a.company_name AS `customer_name`,
  a.ta_id AS `customer_id`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plu`,
  a.PluDescription AS `plu_description`,
  a.OFFER_IDENTIFIER AS `offer_code`,
  a.offer_description AS `item_description`,
  a.order_no AS `pams_booking_id`,
  case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end AS `galaxy_order_id`,
  a.Park AS `theme_park`,
  substr(a.ValidFrom, 1, 4) AS `visit_year`,
  CASE WHEN substr(a.ValidFrom, 6, 2) = '01' THEN 'JAN' WHEN substr(a.ValidFrom, 6, 2) = '02' THEN 'FEB' WHEN substr(a.ValidFrom, 6, 2) = '03' THEN 'MAR' WHEN substr(a.ValidFrom, 6, 2) = '04' THEN 'APR' WHEN substr(a.ValidFrom, 6, 2) = '05' THEN 'MAY' WHEN substr(a.ValidFrom, 6, 2) = '06' THEN 'JUN' WHEN substr(a.ValidFrom, 6, 2) = '07' THEN 'JUL' WHEN substr(a.ValidFrom, 6, 2) = '08' THEN 'AUG' WHEN substr(a.ValidFrom, 6, 2) = '09' THEN 'SEP' WHEN substr(a.ValidFrom, 6, 2) = '10' THEN 'OCT' WHEN substr(a.ValidFrom, 6, 2) = '11' THEN 'NOV' WHEN substr(a.ValidFrom, 6, 2) = '12' THEN 'DEC' ELSE NULL END AS `visit_month`,
  NULLIF(a.ValidFrom, '') AS `visit_start_date`,
  NULLIF(a.SessionTime, '') AS `show_time`,
  substr(a.trans_time, 1, 4) AS `order_open_year`,
  CASE WHEN substr(a.trans_time, 6, 2) = '01' THEN 'JAN' WHEN substr(a.trans_time, 6, 2) = '02' THEN 'FEB' WHEN substr(a.trans_time, 6, 2) = '03' THEN 'MAR' WHEN substr(a.trans_time, 6, 2) = '04' THEN 'APR' WHEN substr(a.trans_time, 6, 2) = '05' THEN 'MAY' WHEN substr(a.trans_time, 6, 2) = '06' THEN 'JUN' WHEN substr(a.trans_time, 6, 2) = '07' THEN 'JUL' WHEN substr(a.trans_time, 6, 2) = '08' THEN 'AUG' WHEN substr(a.trans_time, 6, 2) = '09' THEN 'SEP' WHEN substr(a.trans_time, 6, 2) = '10' THEN 'OCT' WHEN substr(a.trans_time, 6, 2) = '11' THEN 'NOV' WHEN substr(a.trans_time, 6, 2) = '12' THEN 'DEC' ELSE NULL END AS `order_open_month`,
  date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') AS `order_int_month`,
  NULLIF(substr(a.trans_time, 1, 10), '') AS `order_open_date`,
  CASE WHEN a.trans_status = 'Complete' THEN 'Confirmed' ELSE a.trans_status END AS `order_status`,
  a.AgeGroup AS `age_group`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
       a.ticket_qty AS `quantity_ordered`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.product_basic_price AS `ticket_price`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
       a.ticket_qty * a.product_basic_price AS `total_amount`,
  a.sales_person AS `account_manager`,
  a.main_ta_id AS `main_ta_id`,
  getdate() AS `create_time`,
  getdate() AS `update_time`,
  a.ta_name AS `sub_customer_name`,
  a.trans_order_customer_ta_id AS `sub_customer_id`,
  a.offer_name AS `offer_name`,
  a.commission_name AS `incentive_scheme_name`,
  a.trans_type AS `order_type`,
  a.calcu_offer_qty AS `offer_quantity_ordered`,
  a.ParkName AS `theme_park_name`
from parms.silver_job_sit_dws_sales_incentive_report_tmp3 a
;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attendance_incentive_report_p USING DELTA AS
select
  case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end AS `source`,
  a.country AS `country_of_residence`,
  a.market AS `ta_market`,
  a.DICT_NAME_ta_market_name AS `ta_market_name`,
  a.category AS `category_type`,
  a.DICT_NAME_category_name AS `category_name`,
  a.customer_group AS `customer_group`,
  a.DICT_NAME_customer_group_name AS `customer_group_name`,
  a.company_name AS `customer_name`,
  a.ta_id AS `customer_id`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plu`,
  a.PluDescription AS `plu_description`,
  a.OFFER_IDENTIFIER AS `offer_code`,
  a.offer_description AS `item_description`,
  a.order_no AS `pams_booking_id`,
  case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end AS `galaxy_order_id`,
  a.Park AS `theme_park`,
  substr(a.ValidFrom, 1, 4) AS `visit_year`,
  CASE WHEN substr(a.ValidFrom, 6, 2) = '01' THEN 'JAN' WHEN substr(a.ValidFrom, 6, 2) = '02' THEN 'FEB' WHEN substr(a.ValidFrom, 6, 2) = '03' THEN 'MAR' WHEN substr(a.ValidFrom, 6, 2) = '04' THEN 'APR' WHEN substr(a.ValidFrom, 6, 2) = '05' THEN 'MAY' WHEN substr(a.ValidFrom, 6, 2) = '06' THEN 'JUN' WHEN substr(a.ValidFrom, 6, 2) = '07' THEN 'JUL' WHEN substr(a.ValidFrom, 6, 2) = '08' THEN 'AUG' WHEN substr(a.ValidFrom, 6, 2) = '09' THEN 'SEP' WHEN substr(a.ValidFrom, 6, 2) = '10' THEN 'OCT' WHEN substr(a.ValidFrom, 6, 2) = '11' THEN 'NOV' WHEN substr(a.ValidFrom, 6, 2) = '12' THEN 'DEC' ELSE NULL END AS `visit_month`,
  NULLIF(a.ValidFrom, '') AS `visit_start_date`,
  NULLIF(a.SessionTime, '') AS `show_time`,
  substr(a.trans_time, 1, 4) AS `order_open_year`,
  CASE WHEN substr(a.trans_time, 6, 2) = '01' THEN 'JAN' WHEN substr(a.trans_time, 6, 2) = '02' THEN 'FEB' WHEN substr(a.trans_time, 6, 2) = '03' THEN 'MAR' WHEN substr(a.trans_time, 6, 2) = '04' THEN 'APR' WHEN substr(a.trans_time, 6, 2) = '05' THEN 'MAY' WHEN substr(a.trans_time, 6, 2) = '06' THEN 'JUN' WHEN substr(a.trans_time, 6, 2) = '07' THEN 'JUL' WHEN substr(a.trans_time, 6, 2) = '08' THEN 'AUG' WHEN substr(a.trans_time, 6, 2) = '09' THEN 'SEP' WHEN substr(a.trans_time, 6, 2) = '10' THEN 'OCT' WHEN substr(a.trans_time, 6, 2) = '11' THEN 'NOV' WHEN substr(a.trans_time, 6, 2) = '12' THEN 'DEC' ELSE NULL END AS `order_open_month`,
  date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') AS `order_int_month`,
  NULLIF(substr(a.trans_time, 1, 10), '') AS `order_open_date`,
  CASE WHEN a.trans_status = 'Complete' THEN 'Confirmed' ELSE a.trans_status END AS `order_status`,
  substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 1,
              4) AS `attendance_year`,
  CASE WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '01' THEN 'JAN' WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '02' THEN 'FEB' WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '03' THEN 'MAR' WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '04' THEN 'APR' WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '05' THEN 'MAY' WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '06' THEN 'JUN' WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '07' THEN 'JUL' WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '08' THEN 'AUG' WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '09' THEN 'SEP' WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '10' THEN 'OCT' WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '11' THEN 'NOV' WHEN substr(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), 6, 2) = '12' THEN 'DEC' ELSE NULL END AS `attendance_month`,
  NULLIF(date_format(date_add(to_timestamp(a.commodity_status_time, 'yyyy-MM-dd HH:mm:ss'), -1), 'yyyy-MM-dd'), '') AS `attendance_date`,
  a.AgeGroup AS `age_group`,
  a.sum_attendance_number AS `no_of_attendance`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.product_basic_price AS `ticket_price`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       (a.sum_fee_net_amount - a.sum_tax_amount) AS `admission_revenue_exc_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
           * a.sum_commission_fee_amount -
       a.sum_commission_tax_amount AS `fixed_commission_amount_excl_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       a.sum_commission_tax_amount AS `fixed_commission_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       a.sum_commission_fee_amount AS `fixed_commission_inc_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       (a.sum_fee_net_amount - a.sum_tax_amount - a.sum_commission_fee_amount) AS `net_admission_revenue`,
  a.sales_person AS `account_manager`,
  a.eligible AS `eligible`,
  a.main_ta_id AS `main_ta_id`,
  getdate() AS `create_time`,
  getdate() AS `update_time`,
  a.ta_name AS `sub_customer_name`,
  a.trans_order_customer_ta_id AS `sub_customer_id`,
  a.offer_name AS `offer_name`,
  a.commission_name AS `incentive_scheme_name`,
  a.trans_type AS `order_type`,
  a.ParkName AS `theme_park_name`
from parms.silver_job_sit_dws_attendance_incentive_report_p_tmp2 a

;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_fixed_commission USING DELTA AS
select
  NULL AS `id`,
  case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end AS `source`,
  NULLIF(case
                  when a.trans_type = 'refund'
                      then coalesce(e.transaction_date,
                               coalesce(a.commission_status_time, a.trans_time)) 
                  else coalesce(e.transaction_date, a.trans_time)
                  end, '') AS `transaction_date`,
  substr(a.trans_time, 6, 2) AS `transaction_month`,
  a.country AS `country_of_residence`,
  a.category AS `category_type`,
  a.DICT_NAME_category_name AS `category_name`,
  a.customer_group AS `customer_group`,
  a.dict_name_customer_group_name AS `customer_group_name`,
  a.company_name AS `customer_name`,
  case
           when a.account_book_type = 'AR_CREDIT'
               then a.peoplesoft_ar_account_id
           when a.account_book_type = 'E_WALLET'
               then a.peoplesoft_ewallet_id
           else ''
    end AS `people_soft_customer_id`,
  a.agent_ta_mapping_ta_id AS `pams_customer_id`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  coalesce(a.ta_name, '-') AS `gst_indicator`,
  coalesce(a.trans_order_customer_ta_id, '-') AS `commissionable_ta`,
  a.gst_indicator AS `pams_booking_id`,
  a.commissionable_ta AS `galaxy_order_id`,
  a.order_no AS `attraction`,
  case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end AS `confirmation_commission_no`,
  concat(upper(substr(a.trans_type, 1, 1)), substr(a.trans_type, 2)) AS `bci_no`,
  CASE WHEN a.trans_status = 'Complete' THEN 'Confirmed' ELSE a.trans_status END AS `pcc_no`,
  upper(a.park) AS `plu`,
  case
           when a.partnersInvoiceNo = 'CCP0000231383' Then ''
           else a.partnersInvoiceNo end AS `plu_description`,
  a.bci_no AS `offer_code`,
  a.pcc_no AS `item_description`,
  a.plucode AS `age_group`,
  a.PluDescription AS `invoice_amount_excl_gst`,
  a.OFFER_IDENTIFIER AS `gst_amount`,
  a.offer_name AS `invoice_amount_incl_gst`,
  a.offer_description AS `ticket_validity_start_date`,
  a.AgeGroup AS `ticket_quantity`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
    
    
    
    
    
       (a.sum_fee_net_amount - a.sum_tax_amount) AS `commission_amount_excl_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
    
    
    
    
    
       a.sum_tax_amount AS `commission_gst_amount`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.sum_fee_net_amount AS `commission_amount_inc_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
    
    
    
    
    
    
       case
           when a.Package_Flag = 'Y'
               then (b.sum_fee_net_amount - b.sum_tax_amount)
           when a.AttractionGroupType = 'Multiple' and (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null)
               and a.Package_Flag = 'N'
               then (d.sum_fee_net_amount - d.sum_tax_amount)
           when a.sum_NumOfPaxReal > 0
               then (d.sum_fee_net_amount - d.sum_tax_amount)
           else (b.sum_fee_net_amount - b.sum_tax_amount)
           end AS `commission_payment_date`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
    
    
    
    
    
    
       case
           when a.Package_Flag = 'Y'
               then b.sum_tax_amount
           when a.AttractionGroupType = 'Multiple' and (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null)
               and a.Package_Flag = 'N'
               then d.sum_tax_amount
           when a.sum_NumOfPaxReal > 0
               then d.sum_tax_amount
           else b.sum_tax_amount
           end AS `commission_payment_id`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
       case
           when a.Package_Flag = 'Y'
               then b.sum_fee_net_amount
           when a.AttractionGroupType = 'Multiple' and (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null)
               and a.Package_Flag = 'N'
               then d.sum_fee_net_amount
           when a.sum_NumOfPaxReal > 0
               then d.sum_fee_net_amount
           else b.sum_fee_net_amount
           end AS `commission_payment_type`,
  NULLIF(a.ValidFrom, '') AS `payment_mode`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
    
       case
           when a.sum_NumOfPaxReal > 0
               then a.calcu_offer_qty
           else a.sum_product_qty
           end AS `payment_amount`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
    
       a.calcu_offer_qty AS `payment_amount_per_ticket`,
  (a.sum_commission_fee_amount - a.sum_commission_tax_amount) AS `commission_rate_per_ticket_inc_gst`,
  a.sum_commission_tax_amount AS `commission_type`,
  a.sum_commission_fee_amount AS `commission_speed_type_key`,
  case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then (b.sum_commission_fee_amount - b.sum_commission_tax_amount)
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end AS `gst_speed_type_key`,
  case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then b.sum_commission_tax_amount
           else a.sum_commission_tax_amount
    end AS `theme_park`,
  case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then b.sum_commission_fee_amount
           else a.sum_commission_fee_amount
    end AS `account_book_id`,
  NULLIF(a.commission_status_time, '') AS `main_ta_id`,
  a.transaction_id AS `create_time`,
  case
           when a.account_book_type = 'E_WALLET'
               then 'Prepayment'
           else a.account_book_type
    end AS `update_time`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * d.sum_fee_net_amount AS `sub_customer_name`,
  case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end AS `sub_customer_id`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * c.sum_fee_net_amount AS `offer_name`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.product_basic_price AS `total_amount_excl_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
    
    
       a.calcu_offer_unit_price AS `total_gst_amount`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
    
    
    
    
    
    
    
       case
           when a.sum_NumOfPaxReal > 0
               then (a.sum_commission_fee_amount / a.calcu_offer_qty)
           else (a.sum_commission_fee_amount / a.sum_product_qty)
           end AS `total_amount_incl_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
    
    
    
    
    
    
    
    
       case
           when a.sum_NumOfPaxReal > 0
               then (a.sum_commission_fee_amount / a.calcu_offer_qty)
           
           when a.attractiongrouptype = 'Multiple' and (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null)
               then (a.sum_commission_fee_amount / a.sum_product_qty)
           else (b.sum_commission_fee_amount / a.calcu_offer_qty)
           end AS `order_type`,
  a.commission_status AS `order_status`,
  a.attr_fixedspeedtypekey AS `offer_quantity`,
  a.attr_fixedgstspeedtypekey AS `offer_commission_amount_excl_gst`,
  a.park AS `offer_commission_gst_amount`,
  a.account_book_id AS `offer_commission_amount_inc_gst`,
  a.main_ta_id AS `payment_amount_by_plu`,
  getdate() AS `offer_price`,
  getdate() AS `commission_rate_per_offer_inc_gst`,
  a.ParkName AS `theme_park_name`,
  a.invoice_no AS `invoice_no`,
  NULLIF(f.trans_time, '') AS `order_date`,
  g.relation_no AS `relation_no`,
  concat(h.gst_rate, '%') AS `gst_rate`
from parms.silver_job_sit_dws_fixed_commission_rws_tmp3 a
         left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp4 b
     on a.order_no = b.order_no
         and a.offer_no = b.offer_no
         and coalesce(a.fee_id, 0) = coalesce(b.fee_id, 0) left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp5 c
     on a.order_no = c.order_no
         and coalesce(a.fee_id, 0) = coalesce(c.fee_id, 0) left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp6 d
     on a.order_no = d.order_no
         and a.plucode = d.plucode
         and a.ticket_price = d.ticket_price
         and coalesce(a.fee_id, 0) = coalesce(d.fee_id, 0) left join
     (select pams_booking_id,
             transaction_date
      from (select pams_booking_id,
                   transaction_date,
                   ROW_NUMBER() OVER(
                    PARTITION BY pams_booking_id
                    ORDER BY
                      transaction_date desc
                  ) RM
            from (select pams_booking_id,
                         transaction_date
                  from bme.bronze_raw_bmereport__report_fixed_commission_support
                  where (
                      bci_no like '%R'
                          or pcc_no like '%R'
                      ) union all
                  select distinct order_no                                                        pams_booking_id,
                                  date_format(to_date(spec_value, 'yyyyMMdd'), 'yyyy-MM-dd HH:mm:ss') transaction_date
                  from bme.bronze_raw_bme_transaction_migration_test__trans_order_spec
                  where spec_name = 'redressBCInPCC' ) a) t
      where t.rm = 1) e
     on a.order_no = e.pams_booking_id
         left join (select distinct order_No, trans_time
                    from parms.silver_job_sit_correct_trans_order
                    ) f
                   on a.order_No = f.order_No
         left join
     (select distinct filename, relation_no
      from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a) g
     on case when length(a.bci_no) > 0 then a.bci_no else a.pcc_No end = g.filename
         left join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) h
     on a.order_No = h.order_NO

union all
select
  NULL AS `id`,
  source AS `source`,
  NULLIF(transaction_date, '') AS `transaction_date`,
  transaction_month AS `transaction_month`,
  country_of_residence AS `country_of_residence`,
  category_type AS `category_type`,
  category_name AS `category_name`,
  customer_group AS `customer_group`,
  customer_group_name AS `customer_group_name`,
  customer_name AS `customer_name`,
  people_soft_customer_id AS `people_soft_customer_id`,
  cast(pams_customer_id as bigint) AS `pams_customer_id`,
  galaxy_customer_id AS `galaxy_customer_id`,
  sub_customer_name AS `gst_indicator`,
  sub_customer_id AS `commissionable_ta`,
  gst_indicator AS `pams_booking_id`,
  commissionable_ta AS `galaxy_order_id`,
  pams_booking_id AS `attraction`,
  galaxy_order_id AS `confirmation_commission_no`,
  order_type AS `bci_no`,
  order_status AS `pcc_no`,
  attraction AS `plu`,
  confirmation_commission_no AS `plu_description`,
  bci_no AS `offer_code`,
  pcc_no AS `item_description`,
  plu AS `age_group`,
  plu_description AS `invoice_amount_excl_gst`,
  offer_code AS `gst_amount`,
  offer_name AS `invoice_amount_incl_gst`,
  item_description AS `ticket_validity_start_date`,
  age_group AS `ticket_quantity`,
  total_amount_excl_gst AS `commission_amount_excl_gst`,
  total_gst_amount AS `commission_gst_amount`,
  total_amount_incl_gst AS `commission_amount_inc_gst`,
  invoice_amount_excl_gst AS `commission_payment_date`,
  gst_amount AS `commission_payment_id`,
  invoice_amount_incl_gst AS `commission_payment_type`,
  NULLIF(ticket_validity_start_date, '') AS `payment_mode`,
  ticket_quantity AS `payment_amount`,
  offer_quantity AS `payment_amount_per_ticket`,
  commission_amount_excl_gst AS `commission_rate_per_ticket_inc_gst`,
  commission_gst_amount AS `commission_type`,
  commission_amount_inc_gst AS `commission_speed_type_key`,
  offer_commission_amount_excl_gst AS `gst_speed_type_key`,
  offer_commission_gst_amount AS `theme_park`,
  offer_commission_amount_inc_gst AS `account_book_id`,
  NULLIF(commission_payment_date, '') AS `main_ta_id`,
  commission_payment_id AS `create_time`,
  case
           when commission_payment_type = 'E_WALLET'
               then 'Prepayment'
           else commission_payment_type
           end AS `update_time`,
  payment_amount_by_plu AS `sub_customer_name`,
  case
           when payment_mode = 'eWallet'
               then 'Prepayment'
           else payment_mode end AS `sub_customer_id`,
  payment_amount AS `offer_name`,
  payment_amount_per_ticket AS `total_amount_excl_gst`,
  offer_price AS `total_gst_amount`,
  commission_rate_per_ticket_inc_gst AS `total_amount_incl_gst`,
  commission_rate_per_offer_inc_gst AS `order_type`,
  commission_type AS `order_status`,
  commission_speed_type_key AS `offer_quantity`,
  gst_speed_type_key AS `offer_commission_amount_excl_gst`,
  theme_park AS `offer_commission_gst_amount`,
  account_book_id AS `offer_commission_amount_inc_gst`,
  cast(main_ta_id as bigint) AS `payment_amount_by_plu`,
  getdate() AS `offer_price`,
  getdate() AS `commission_rate_per_offer_inc_gst`,
  theme_park_name AS `theme_park_name`,
  invoice_no AS `invoice_no`,
  NULLIF(f1.trans_time, '') AS `order_date`,
  g.relation_No AS `relation_no`,
  concat(h.gst_rate, '%') AS `gst_rate`
from bme.bronze_raw_bmereport__report_fixed_commission_support a
         left join (select distinct order_No, trans_time
                    from parms.silver_job_sit_correct_trans_order
                    ) f1
                   on a.pams_booking_id = f1.order_No
         left join
     (select distinct filename, relation_no
      from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a) g
     on case when length(a.bci_no) > 0 then a.bci_no else a.pcc_No end = g.filename
         left join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) h
     on a.pams_booking_id = h.order_NO

;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_fixed_commission_ta USING DELTA AS
select case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end                                                                as source
     , NULLIF(case
                  when a.trans_type = 'refund'
                      then coalesce(e.transaction_date,
                               coalesce(a.commission_status_time, a.trans_time)) 
                  else coalesce(e.transaction_date, a.trans_time)
                  end, '')                                             as transaction_date
     , substr(a.trans_time, 6, 2)                                      as transaction_month
     , a.order_no                                                      as pams_booking_id
     , case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end                                                                as galaxy_order_id
     , a.park                                                          as attraction
     
     , a.partnersInvoiceNo                                             as confirmation_commission_no
     , a.bci_no
     , a.pcc_no
     , a.OFFER_IDENTIFIER                                              as offer_code
     , a.AgeGroup                                                      as age_group
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       case
           when a.Package_Flag = 'Y'
               then (b.sum_fee_net_amount - b.sum_tax_amount)
           when a.AttractionGroupType = 'Multiple' and (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null)
               and a.Package_Flag = 'N'
               then (d.sum_fee_net_amount - d.sum_tax_amount)
           when a.BundleName is not null 
               then (b.sum_fee_net_amount - b.sum_tax_amount)
           when a.sum_NumOfPaxReal > 0
               then (d.sum_fee_net_amount - d.sum_tax_amount)
           else (c.sum_fee_net_amount - c.sum_tax_amount)
           end                                                         as invoice_amount_excl_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       case
           when a.Package_Flag = 'Y'
               then b.sum_tax_amount
           when a.AttractionGroupType = 'Multiple' and (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null)
               and a.Package_Flag = 'N'
               then d.sum_tax_amount
           when a.BundleName is not null 
               then b.sum_tax_amount
           when a.sum_NumOfPaxReal > 0
               then d.sum_tax_amount
           else c.sum_tax_amount
           end                                                         as gst_amount
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
    
       case
           when a.Package_Flag = 'Y'
               then b.sum_fee_net_amount
           when a.AttractionGroupType = 'Multiple' and (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null)
               and a.Package_Flag = 'N'
               then d.sum_fee_net_amount
           when a.BundleName is not null 
               then b.sum_fee_net_amount
           when a.sum_NumOfPaxReal > 0
               then d.sum_fee_net_amount
           else c.sum_fee_net_amount
           end                                                         as invoice_amount_incl_gst
     , NULLIF(a.ValidFrom, '')                                         as ticket_validity_start_date
     , NULLIF(a.commission_status_time, '')                            as commission_payment_date
     , a.transaction_id                                                as commission_payment_id

     , case
           when a.account_book_type = 'E_WALLET'
               then 'Prepayment'
           else a.account_book_type
    end                                                                as commission_payment_type
     , case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end                                        payment_mode

     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * c.sum_fee_net_amount                                             as payment_amount
     , a.commission_status                                             as commission_type
     
     
     , ''                                                              as commission_speed_type_key
     , ''                                                              as gst_speed_type_key
     , a.park                                                          as theme_park
     , a.account_book_id
     , a.main_ta_id
     , getdate()                                                       as create_time
     , getdate()                                                       as update_time
     , a.offer_name
     , upper(a.trans_type)                                             as order_type
     , CASE WHEN a.trans_status = 'Complete' THEN 'Confirmed' ELSE a.trans_status END as order_status
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
       a.calcu_offer_qty                                               as offer_quantity
     , case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then (b.sum_commission_fee_amount - b.sum_commission_tax_amount)
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end                                                                as offer_commission_amount_excl_gst
     , case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then b.sum_commission_tax_amount
           else a.sum_commission_tax_amount
    end                                                                as offer_comision_gst
     , case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then b.sum_commission_fee_amount
           else a.sum_commission_fee_amount
    end                                                                as offer_commission_amount_inc_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
       a.calcu_offer_unit_price                                        as offer_price
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
    
    
    
    
    
    
    
    
       case
           when a.sum_NumOfPaxReal > 0
               then (a.sum_commission_fee_amount / a.calcu_offer_qty)
           when a.attractiongrouptype = 'Multiple' and (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null)
               then (a.sum_commission_fee_amount / a.sum_product_qty)
           else (b.sum_commission_fee_amount / a.calcu_offer_qty)
           end                                                         as commission_rate_per_offer_inc_gst
     , case
           when a.order_no = 'BME221227000223'
               then substr(a.ParkName, 1, 127)
           else a.ParkName end                                         as theme_park_name
     , a.company_name                                                  as customer_name
     , a.agent_ta_mapping_ta_id                                        as pams_customer_id
     , NULLIF(f1.trans_time, '')                                          order_date_special_define
     , g.relation_no
     , concat(h.gst_rate, '%')                                            gst_rate
     
from parms.silver_job_sit_dws_fixed_commission_rws_tmp3_1 a
         left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp4 b
     on a.order_no = b.order_no
         and a.offer_no = b.offer_no
         and coalesce(a.fee_id, 0) = coalesce(b.fee_id, 0) left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp5 c
     on a.order_no = c.order_no
         and coalesce(a.fee_id, 0) = coalesce(c.fee_id, 0) left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp8 d
     on a.order_no = d.order_no
         and a.offer_no = d.offer_no
         and coalesce(a.agegroup, 0) = coalesce(d.agegroup, 0)
         and coalesce(a.park, 0) = coalesce(d.park, 0)
         and coalesce(a.fee_id, 0) = coalesce(d.fee_id, 0) left join
     (select pams_booking_id,
             transaction_date
      from (select pams_booking_id,
                   transaction_date,
                   ROW_NUMBER() OVER(
                    PARTITION BY pams_booking_id
                    ORDER BY
                      transaction_date desc
                  ) RM
            from (select pams_booking_id,
                         transaction_date
                  from bme.bronze_raw_bmereport__report_fixed_commission_support
                  where (
                      bci_no like '%R'
                          or pcc_no like '%R'
                      ) union all
                  select distinct order_no                                                        pams_booking_id,
                                  date_format(to_date(spec_value, 'yyyyMMdd'), 'yyyy-MM-dd HH:mm:ss') transaction_date
                  from bme.bronze_raw_bme_transaction_migration_test__trans_order_spec
                  where spec_name = 'redressBCInPCC' ) a) t
      where t.rm = 1) e
     on a.order_no = e.pams_booking_id
         left join (select distinct order_No, trans_time
                    from parms.silver_job_sit_correct_trans_order
                    ) f1
                   on a.order_no = f1.order_No
         left join
     (select distinct filename, relation_no
      from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge) g
     on case when length(a.bci_no) > 0 then a.bci_no else a.pcc_No end = g.filename
         left join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) h
     on a.order_No = h.order_NO

union all
select a.source
     , NULLIF(a.transaction_date, '')
     , a.transaction_month
     , a.pams_booking_id
     , a.galaxy_order_id
     , a.attraction
     , a.confirmation_commission_no
     , a.bci_no
     , a.pcc_no
     , a.offer_code
     , a.age_group
     , a.invoice_amount_excl_gst
     , a.gst_amount
     , a.invoice_amount_incl_gst
     , NULLIF(a.ticket_validity_start_date, '')
     , NULLIF(a.commission_payment_date, '')
     , a.commission_payment_id

     , case
           when a.commission_payment_type = 'E_WALLET'
               then 'Prepayment'
           else a.commission_payment_type
    end                                   as commission_payment_type
     , case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end           payment_mode
     , a.payment_amount
     , a.commission_type
     , a.commission_speed_type_key
     , a.gst_speed_type_key
     , a.theme_park
     , a.account_book_id
     , cast(a.main_ta_id as bigint)       as main_ta_id
     , getdate()                          as create_time
     , getdate()                          as update_time
     , a.offer_name
     , a.order_type
     , a.order_status
     , a.offer_quantity
     , a.offer_commission_amount_excl_gst
     , a.offer_commission_gst_amount
     , a.offer_commission_amount_inc_gst
     , a.offer_price
     , a.commission_rate_per_offer_inc_gst
     , a.theme_park_name
     , a.customer_name
     , cast(a.pams_customer_id as bigint) as pams_customer_id
     , NULLIF(f1.trans_time, '')             order_date_special_define
     , g.filename
     , concat(h.gst_rate, '%')               gst_rate
     
from bme.bronze_raw_bmereport__report_fixed_commission_support a
         left join (select distinct order_No, trans_time
                    from parms.silver_job_sit_correct_trans_order
                    ) f1
                   on a.pams_booking_id = f1.order_No
         left join
     (select distinct filename, relation_no
      from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a) g
     on case when length(a.bci_no) > 0 then a.bci_no else a.pcc_No end = g.filename
         left join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) h
     on a.pams_booking_id = h.order_NO
;
