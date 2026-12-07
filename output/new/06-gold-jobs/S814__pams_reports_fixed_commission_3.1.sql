-- ---------------------------------------------------------------------------
-- key      : S814
-- job      : pams_reports_fixed_commission_3.1
-- layer    : gold
-- variant  : new
-- target(s): parms.silver_job_sit_dws_sales_incentive_report, parms.silver_job_sit_dws_attendance_incentive_report_p, parms.gold_report_bmereport_report_fixed_commission, parms.gold_report_bmereport_report_fixed_commission_ta
-- baseline : dataworks-new/_parse/code/pams_reports_fixed_commission_3.1.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'pipes': 0, 'decode': 7, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 0, 'datefunc': 50, 'trunc': 0, 'star': 0, 'cte_insert': 2}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_dws_sales_incentive_report: 38 列 1:1; silver_job_sit_dws_attendance_incentive_report_p: 49 列 1:1; gold_report_bmereport_report_fixed_commission: 列数不匹配 n=75 契约=69(期望 68)，跳过; gold_report_bmereport_report_fixed_commission_ta: 列数不匹配 n=46 契约=45(期望 44)，跳过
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
with fc_base as (
select case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end                                                                as source
     , NULLIF(case
                  when a.trans_type = 'refund'
                      then nvl(e.transaction_date,
                               nvl(a.commission_status_time, a.trans_time)) 
                  else nvl(e.transaction_date, a.trans_time)
                  end, '')                                             as transaction_date
     , substr(a.trans_time, 6, 2)                                      as transaction_month
     , a.country                                                       as country_of_residence
     , a.category                                                      as category_type
     , a.DICT_NAME_category_name                                       as category_name
     , a.customer_group
     , a.dict_name_customer_group_name                                 as customer_group_name
     , a.company_name                                                  as customer_name
     , case
           when a.account_book_type = 'AR_CREDIT'
               then a.peoplesoft_ar_account_id
           when a.account_book_type = 'E_WALLET'
               then a.peoplesoft_ewallet_id
           else ''
    end                                                                as people_soft_customer_id
     , a.agent_ta_mapping_ta_id                                        as pams_customer_id
     , a.galaxy_customer_id
     , nvl(a.ta_name, '-')                                             as sub_customer_name
     , nvl(a.trans_order_customer_ta_id, '-')                          as sub_customer_id
     , a.gst_indicator
     , a.commissionable_ta                                             as commissionable_TA
     , a.order_no                                                      as pams_booking_id
     , case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end                                                                as galaxy_order_id
     , upper(substr(a.trans_type, 1, 1)) || substr(a.trans_type, 2)    as order_type
     , decode(a.trans_status, 'Complete', 'Confirmed', a.trans_status) as order_status
     , upper(a.park)                                                   as attraction
     
     , case
           when a.partnersInvoiceNo = 'CCP0000231383' Then ''
           else a.partnersInvoiceNo end                                as confirmation_commission_no
     
     
     
     
     
     
     
     
     , a.bci_no
     , a.pcc_no
     , a.plucode                                                       as plu
     , a.PluDescription                                                as plu_description
     , a.OFFER_IDENTIFIER                                              as offer_code
     , a.offer_name
     
     , a.offer_description                                             as item_description
     , a.AgeGroup                                                      as age_group
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
    
    
    
    
    
       (a.sum_fee_net_amount - a.sum_tax_amount)                       as total_amount_excl_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
    
    
    
    
    
       a.sum_tax_amount                                                as total_gst_amount
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.sum_fee_net_amount                                             as total_amount_incl_gst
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
           when a.sum_NumOfPaxReal > 0
               then (d.sum_fee_net_amount - d.sum_tax_amount)
           else (b.sum_fee_net_amount - b.sum_tax_amount)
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
           when a.sum_NumOfPaxReal > 0
               then d.sum_tax_amount
           else b.sum_tax_amount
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
           when a.sum_NumOfPaxReal > 0
               then d.sum_fee_net_amount
           else b.sum_fee_net_amount
           end                                                         as invoice_amount_incl_gst
     , NULLIF(a.ValidFrom, '')                                         as ticket_validity_start_date
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
    
       case
           when a.sum_NumOfPaxReal > 0
               then a.calcu_offer_qty
           else a.sum_product_qty
           end                                                         as ticket_quantity
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * 
    
       a.calcu_offer_qty                                               as offer_quantity
     , (a.sum_commission_fee_amount - a.sum_commission_tax_amount)     as commission_amount_excl_gst
     , a.sum_commission_tax_amount                                     as commission_gst_amount
     , a.sum_commission_fee_amount                                     as commission_amount_inc_gst
     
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
     
     
     
     
     
     
     , NULLIF(a.commission_status_time, '')                            as commission_payment_date
     , a.transaction_id                                                as commission_payment_id
     , case
           when a.account_book_type = 'E_WALLET'
               then 'Prepayment'
           else a.account_book_type
    end                                                                as commission_payment_type
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * d.sum_fee_net_amount                                             as payment_amount_by_plu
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
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.product_basic_price                                            as payment_amount_per_ticket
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
           else (a.sum_commission_fee_amount / a.sum_product_qty)
           end                                                         as commission_rate_per_ticket_inc_gst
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
     , a.commission_status                                             as commission_type
     , a.attr_fixedspeedtypekey                                        as commission_speed_type_key
     , a.attr_fixedgstspeedtypekey                                     as gst_speed_type_key
     , a.park                                                          as theme_park
     , a.account_book_id
     , a.main_ta_id
     , getdate()                                                       as create_time
     , getdate()                                                       as update_time
     , a.ParkName                                                      as theme_park_name
     , a.invoice_no
     , NULLIF(f.trans_time, '')                                           order_date_special_define
     , g.relation_no
     , concat(h.gst_rate, '%')                                            gst_rate
     
     
     , NULLIF(case
                  when a.trans_type = 'refund'
                      then nvl(a.commission_status_time, a.trans_time)
                  else a.trans_time
                  end, '')                                             as sap_transaction_date
     , a.has_psft
     , a.has_sap
     , a.account_book_type                                             as bt
     , a.sap_ar_account_id
     , a.sap_ewallet_id
     , a.sap_commission_invoice_no                                     as si_comm
     , a.sap_fliptopup_invoice_no                                      as si_flip
     , a.sap_gl_account
     , a.sap_profit_center
     , a.sap_cost_center
     
     
     
     , a.offer_no                                                     as g_offer_no
     , a.fee_id                                                       as g_fee_id
     , a.ticket_price                                                 as g_ticket_price
     , a.inure_time                                                   as g_inure_time
     , a.sessiontime                                                  as g_sessiontime
     , a.trans_time                                                   as g_trans_time
     , a.trans_fee                                                    as g_trans_fee
     , a.comments                                                     as g_comments
     , a.ta_id                                                        as g_ta_id
     , a.market                                                       as g_market
     , a.sales_person                                                 as g_sales_person
     , a.redressBCInPCC                                               as g_redressbcinpcc
     , a.Package_Flag                                                 as g_package_flag
     , a.TicketType                                                   as g_tickettype
     , a.AttractionGroupType                                          as g_attractiongrouptype
     , a.content_value                                                as g_content_value
     , a.sum_NumOfPaxReal                                             as g_sum_numofpaxreal
     , a.voucheronly                                                  as g_voucheronly
     , a.BundleName                                                   as g_bundlename
     , a.sum_plu_benefit_voucher_amount                               as g_sum_plu_benefit_voucher_amount
     , a.sum_plu_benefit_voucher_tax                                  as g_sum_plu_benefit_voucher_tax
     , a.ticket_quantity                                              as g_ticket_quantity
     , a.sum_product_qty                                              as g_sum_product_qty
     , a.ORDER_SOURCE_CHANNEL                                         as g_order_source_channel
     , a.trans_channel                                                as g_trans_channel
     , a.trans_type                                                   as g_trans_type
     , a.trans_status                                                 as g_trans_status
     , a.partnersInvoiceNo                                            as g_partnersinvoiceno
     , a.rwsreferenceno                                               as g_rwsreferenceno
     , a.payment_mode                                                 as g_payment_mode
     , a.account_book_type                                            as g_account_book_type
     , a.ta_name                                                      as g_ta_name
     , a.trans_order_customer_ta_id                                   as g_trans_order_customer_ta_id
     
from parms.silver_job_sit_dws_fixed_commission_rws_tmp3 a
         left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp4 b
     on a.order_no = b.order_no
         and a.offer_no = b.offer_no
         and nvl(a.fee_id, 0) = nvl(b.fee_id, 0) left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp5 c
     on a.order_no = c.order_no
         and nvl(a.fee_id, 0) = nvl(c.fee_id, 0) left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp6 d
     on a.order_no = d.order_no
         and a.plucode = d.plucode
         and a.ticket_price = d.ticket_price
         and nvl(a.fee_id, 0) = nvl(d.fee_id, 0) left join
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
                  from bme.bronze_raw_report_report_fixed_commission_support
                  where (
                      bci_no like '%R'
                          or pcc_no like '%R'
                      ) union all
                  select distinct order_no                                                        pams_booking_id,
                                  date_format(to_date(spec_value, 'yyyyMMdd'), 'yyyy-MM-dd HH:mm:ss') transaction_date
                  from bme.bronze_raw_transaction_trans_order_spec
                  where spec_name = 'redressBCInPCC' ) a) t
      where t.rm = 1) e
     on a.order_no = e.pams_booking_id
         left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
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

)
select source
     , transaction_date
     , transaction_month
     , country_of_residence
     , category_type
     , category_name
     , customer_group
     , customer_group_name
     , customer_name
     , people_soft_customer_id
     , pams_customer_id
     , galaxy_customer_id
     , sub_customer_name
     , sub_customer_id
     , gst_indicator
     , commissionable_TA
     , pams_booking_id
     , galaxy_order_id
     , order_type
     , order_status
     , attraction
     , confirmation_commission_no
     , bci_no
     , pcc_no
     , plu
     , plu_description
     , offer_code
     , offer_name
     , item_description
     , age_group
     , total_amount_excl_gst
     , total_gst_amount
     , total_amount_incl_gst
     , invoice_amount_excl_gst
     , gst_amount
     , invoice_amount_incl_gst
     , ticket_validity_start_date
     , ticket_quantity
     , offer_quantity
     , commission_amount_excl_gst
     , commission_gst_amount
     , commission_amount_inc_gst
     , offer_commission_amount_excl_gst
     , offer_comision_gst
     , offer_commission_amount_inc_gst
     , commission_payment_date
     , commission_payment_id
     , commission_payment_type
     , payment_amount_by_plu
     , payment_mode
     , payment_amount
     , payment_amount_per_ticket
     , offer_price
     , commission_rate_per_ticket_inc_gst
     , commission_rate_per_offer_inc_gst
     , commission_type
     , commission_speed_type_key
     , gst_speed_type_key
     , theme_park
     , account_book_id
     , main_ta_id
     , create_time
     , update_time
     , theme_park_name
     , invoice_no
     , order_date_special_define
     , relation_no
     , gst_rate
     , 'PSFT'                   as source_system              
     , cast(null as string)     as sap_customer_id            
     , cast(null as string)     as sap_commission_invoice_no  
     , cast(null as string)     as fliptopup_invoice_no       
     , cast(null as string)     as sap_gl_account             
     , cast(null as string)     as sap_profit_center          
     , cast(null as string)     as sap_cost_center            
     
from fc_base
where has_psft = 'Y'
union all



select s.source
     , s.sap_transaction_date   as transaction_date
     , s.transaction_month
     , s.country_of_residence
     , s.category_type
     , s.category_name
     , s.customer_group
     , s.customer_group_name
     , s.customer_name
     , cast(null as string)     as people_soft_customer_id
     , s.pams_customer_id
     , s.galaxy_customer_id
     , s.sub_customer_name
     , s.sub_customer_id
     , s.gst_indicator
     , s.commissionable_TA
     , s.pams_booking_id
     , s.galaxy_order_id
     , s.order_type
     , s.order_status
     , s.attraction
     , s.confirmation_commission_no
     , cast(null as string)     as bci_no
     , cast(null as string)     as pcc_no
     , s.plu
     , s.plu_description
     , s.offer_code
     , s.offer_name
     , s.item_description
     , s.age_group
     , s.total_amount_excl_gst
     , s.total_gst_amount
     , s.total_amount_incl_gst
     , s.invoice_amount_excl_gst
     , s.gst_amount
     , s.invoice_amount_incl_gst
     , s.ticket_validity_start_date
     , s.ticket_quantity
     , s.offer_quantity
     , s.commission_amount_excl_gst
     , s.commission_gst_amount
     , s.commission_amount_inc_gst
     , s.offer_commission_amount_excl_gst
     , s.offer_comision_gst
     , s.offer_commission_amount_inc_gst
     , s.commission_payment_date
     , s.commission_payment_id
     , s.commission_payment_type
     , s.payment_amount_by_plu
     , s.payment_mode
     , s.payment_amount
     , s.payment_amount_per_ticket
     , s.offer_price
     , s.commission_rate_per_ticket_inc_gst
     , s.commission_rate_per_offer_inc_gst
     , s.commission_type
     , cast(null as string)     as commission_speed_type_key
     , cast(null as string)     as gst_speed_type_key
     , s.theme_park
     , s.account_book_id
     , s.main_ta_id
     , getdate()                as create_time
     , getdate()                as update_time
     , s.theme_park_name
     , cast(null as string)     as invoice_no
     , s.order_date_special_define
     , cast(null as string)     as relation_no
     , s.gst_rate
     , 'SAP'                    as source_system
     , s.sap_customer_id                                        
     , s.si_comm                as sap_commission_invoice_no    
     , s.si_flip                as fliptopup_invoice_no         
     , s.sap_gl_account
     , s.sap_profit_center
     , s.sap_cost_center
     
from (select distinct
             source
           , sap_transaction_date
           , transaction_month
           , country_of_residence
           , category_type
           , category_name
           , customer_group
           , customer_group_name
           , customer_name
           , pams_customer_id
           , galaxy_customer_id
           , sub_customer_name
           , sub_customer_id
           , gst_indicator
           , commissionable_TA
           , pams_booking_id
           , galaxy_order_id
           , order_type
           , order_status
           , attraction
           , confirmation_commission_no
           , plu
           , plu_description
           , offer_code
           , offer_name
           , item_description
           , age_group
           , total_amount_excl_gst
           , total_gst_amount
           , total_amount_incl_gst
           , invoice_amount_excl_gst
           , gst_amount
           , invoice_amount_incl_gst
           , ticket_validity_start_date
           , ticket_quantity
           , offer_quantity
           , commission_amount_excl_gst
           , commission_gst_amount
           , commission_amount_inc_gst
           , offer_commission_amount_excl_gst
           , offer_comision_gst
           , offer_commission_amount_inc_gst
           , commission_payment_date
           , commission_payment_id
           , commission_payment_type
           , payment_amount_by_plu
           , payment_mode
           , payment_amount
           , payment_amount_per_ticket
           , offer_price
           , commission_rate_per_ticket_inc_gst
           , commission_rate_per_offer_inc_gst
           , commission_type
           , commission_speed_type_key  as k1   
           , gst_speed_type_key         as k2   
           , theme_park
           , account_book_id
           , main_ta_id
           , theme_park_name
           , order_date_special_define
           , gst_rate
           , case bt
                 when 'AR_CREDIT' then sap_ar_account_id
                 when 'E_WALLET' then sap_ewallet_id
             end                        as sap_customer_id
           , si_comm
           , si_flip
           , sap_gl_account
           , sap_profit_center
           , sap_cost_center
           
           , g_offer_no
           , g_fee_id
           , g_ticket_price
           , g_inure_time
           , g_sessiontime
           , g_trans_time
           , g_trans_fee
           , g_comments
           , g_ta_id
           , g_market
           , g_sales_person
           , g_redressbcinpcc
           , g_package_flag
           , g_tickettype
           , g_attractiongrouptype
           , g_content_value
           , g_sum_numofpaxreal
           , g_voucheronly
           , g_bundlename
           , g_sum_plu_benefit_voucher_amount
           , g_sum_plu_benefit_voucher_tax
           , g_ticket_quantity
           , g_sum_product_qty
           , g_order_source_channel
           , g_trans_channel
           , g_trans_type
           , g_trans_status
           , g_partnersinvoiceno
           , g_rwsreferenceno
           , g_payment_mode
           , g_account_book_type
           , g_ta_name
           , g_trans_order_customer_ta_id
           
      from fc_base
      where has_sap = 'Y') s
union all

select source,
       NULLIF(transaction_date, ''),
       transaction_month,
       country_of_residence,
       category_type,
       category_name,
       customer_group,
       customer_group_name,
       customer_name,
       people_soft_customer_id,
       cast(pams_customer_id as bigint) as pams_customer_id,
       galaxy_customer_id,
       sub_customer_name,
       sub_customer_id,
       gst_indicator,
       commissionable_ta,
       pams_booking_id,
       galaxy_order_id,
       order_type,
       order_status,
       attraction,
       confirmation_commission_no,
       bci_no,
       pcc_no,
       plu,
       plu_description,
       offer_code,
       offer_name,
       item_description,
       age_group,
       total_amount_excl_gst,
       total_gst_amount,
       total_amount_incl_gst,
       invoice_amount_excl_gst,
       gst_amount,
       invoice_amount_incl_gst,
       NULLIF(ticket_validity_start_date, ''),
       ticket_quantity,
       offer_quantity,
       commission_amount_excl_gst,
       commission_gst_amount,
       commission_amount_inc_gst,
       offer_commission_amount_excl_gst,
       offer_commission_gst_amount,
       offer_commission_amount_inc_gst,
       NULLIF(commission_payment_date, ''),
       commission_payment_id,
       case
           when commission_payment_type = 'E_WALLET'
               then 'Prepayment'
           else commission_payment_type
           end                          as commission_payment_type,
       payment_amount_by_plu,
       case
           when payment_mode = 'eWallet'
               then 'Prepayment'
           else payment_mode end           payment_mode,
       payment_amount,
       payment_amount_per_ticket,
       offer_price,
       commission_rate_per_ticket_inc_gst,
       commission_rate_per_offer_inc_gst,
       commission_type,
       commission_speed_type_key,
       gst_speed_type_key,
       theme_park,
       account_book_id,
       cast(main_ta_id as bigint)       as main_ta_id,
       getdate()                        as create_time,
       getdate()                        as update_time,
       theme_park_name,
       invoice_no,
       NULLIF(f1.trans_time, '')           order_date_special_define,
       g.relation_No,
       concat(h.gst_rate, '%')             gst_rate,
       'PSFT'                           as source_system,             
       cast(null as string)             as sap_customer_id,           
       cast(null as string)             as sap_commission_invoice_no, 
       cast(null as string)             as fliptopup_invoice_no,      
       cast(null as string)             as sap_gl_account,            
       cast(null as string)             as sap_profit_center,         
       cast(null as string)             as sap_cost_center
from bme.bronze_raw_report_report_fixed_commission_support a
         left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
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
with fc_ta_base as (
select case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end                                                                as source
     , NULLIF(case
                  when a.trans_type = 'refund'
                      then nvl(e.transaction_date,
                               nvl(a.commission_status_time, a.trans_time)) 
                  else nvl(e.transaction_date, a.trans_time)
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
     , decode(a.trans_status, 'Complete', 'Confirmed', a.trans_status) as order_status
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
     
     
     , NULLIF(case
                  when a.trans_type = 'refund'
                      then nvl(a.commission_status_time, a.trans_time)
                  else a.trans_time
                  end, '')                                             as sap_transaction_date
     , a.has_psft
     , a.has_sap
     , a.sap_commission_invoice_no                                     as si_comm
     , a.sap_fliptopup_invoice_no                                      as si_flip
     
     
     , a.offer_no                                                     as g_offer_no
     , a.fee_id                                                       as g_fee_id
     , a.inure_time                                                   as g_inure_time
     , a.trans_time                                                   as g_trans_time
     , a.comments                                                     as g_comments
     , a.redressBCInPCC                                               as g_redressbcinpcc
     , a.offer_description                                            as g_offer_description
     , a.Package_Flag                                                 as g_package_flag
     , a.AttractionGroupType                                          as g_attractiongrouptype
     , a.VoucherOnly                                                  as g_voucheronly
     , a.BundleName                                                   as g_bundlename
     , a.gst_indicator                                                as g_gst_indicator
     , a.sum_NumOfPaxReal                                             as g_sum_numofpaxreal
     , a.sum_product_qty                                              as g_sum_product_qty
     , a.sum_fee_net_amount                                           as g_sum_fee_net_amount
     , a.sum_tax_amount                                               as g_sum_tax_amount
     , a.sum_commission_fee_amount                                    as g_sum_commission_fee_amount
     , a.sum_commission_tax_amount                                    as g_sum_commission_tax_amount
     , a.sum_offer_benefit_voucher_amount                             as g_sum_offer_benefit_voucher_amount
     , a.sum_offer_benefit_voucher_tax                                as g_sum_offer_benefit_voucher_tax
     , a.ORDER_SOURCE_CHANNEL                                         as g_order_source_channel
     , a.trans_channel                                                as g_trans_channel
     , a.trans_type                                                   as g_trans_type
     , a.trans_status                                                 as g_trans_status
     , a.rwsreferenceno                                               as g_rwsreferenceno
     , a.ParkName                                                     as g_parkname
     , a.payment_mode                                                 as g_payment_mode
     , a.account_book_type                                            as g_account_book_type
     
from parms.silver_job_sit_dws_fixed_commission_rws_tmp3_1 a
         left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp4 b
     on a.order_no = b.order_no
         and a.offer_no = b.offer_no
         and nvl(a.fee_id, 0) = nvl(b.fee_id, 0) left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp5 c
     on a.order_no = c.order_no
         and nvl(a.fee_id, 0) = nvl(c.fee_id, 0) left join
     parms.silver_job_sit_dws_fixed_commission_rws_tmp8 d
     on a.order_no = d.order_no
         and a.offer_no = d.offer_no
         and nvl(a.agegroup, 0) = nvl(d.agegroup, 0)
         and nvl(a.park, 0) = nvl(d.park, 0)
         and nvl(a.fee_id, 0) = nvl(d.fee_id, 0) left join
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
                  from bme.bronze_raw_report_report_fixed_commission_support
                  where (
                      bci_no like '%R'
                          or pcc_no like '%R'
                      ) union all
                  select distinct order_no                                                        pams_booking_id,
                                  date_format(to_date(spec_value, 'yyyyMMdd'), 'yyyy-MM-dd HH:mm:ss') transaction_date
                  from bme.bronze_raw_transaction_trans_order_spec
                  where spec_name = 'redressBCInPCC' ) a) t
      where t.rm = 1) e
     on a.order_no = e.pams_booking_id
         left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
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

)
select source
     , transaction_date
     , transaction_month
     , pams_booking_id
     , galaxy_order_id
     , attraction
     , confirmation_commission_no
     , bci_no
     , pcc_no
     , offer_code
     , age_group
     , invoice_amount_excl_gst
     , gst_amount
     , invoice_amount_incl_gst
     , ticket_validity_start_date
     , commission_payment_date
     , commission_payment_id
     , commission_payment_type
     , payment_mode
     , payment_amount
     , commission_type
     , commission_speed_type_key
     , gst_speed_type_key
     , theme_park
     , account_book_id
     , main_ta_id
     , create_time
     , update_time
     , offer_name
     , order_type
     , order_status
     , offer_quantity
     , offer_commission_amount_excl_gst
     , offer_comision_gst
     , offer_commission_amount_inc_gst
     , offer_price
     , commission_rate_per_offer_inc_gst
     , theme_park_name
     , customer_name
     , pams_customer_id
     , order_date_special_define
     , relation_no
     , gst_rate
     , 'PSFT'                   as source_system              
     , cast(null as string)     as sap_commission_invoice_no  
     , cast(null as string)     as fliptopup_invoice_no       
     
from fc_ta_base
where has_psft = 'Y'
union all


select s.source
     , s.sap_transaction_date   as transaction_date
     , s.transaction_month
     , s.pams_booking_id
     , s.galaxy_order_id
     , s.attraction
     , s.confirmation_commission_no
     , cast(null as string)     as bci_no
     , cast(null as string)     as pcc_no
     , s.offer_code
     , s.age_group
     , s.invoice_amount_excl_gst
     , s.gst_amount
     , s.invoice_amount_incl_gst
     , s.ticket_validity_start_date
     , s.commission_payment_date
     , s.commission_payment_id
     , s.commission_payment_type
     , s.payment_mode
     , s.payment_amount
     , s.commission_type
     , s.commission_speed_type_key
     , s.gst_speed_type_key
     , s.theme_park
     , s.account_book_id
     , s.main_ta_id
     , getdate()                as create_time
     , getdate()                as update_time
     , s.offer_name
     , s.order_type
     , s.order_status
     , s.offer_quantity
     , s.offer_commission_amount_excl_gst
     , s.offer_comision_gst
     , s.offer_commission_amount_inc_gst
     , s.offer_price
     , s.commission_rate_per_offer_inc_gst
     , s.theme_park_name
     , s.customer_name
     , s.pams_customer_id
     , s.order_date_special_define
     , cast(null as string)     as relation_no
     , s.gst_rate
     , 'SAP'                    as source_system
     , s.si_comm                as sap_commission_invoice_no    
     , s.si_flip                as fliptopup_invoice_no         
     
from (select distinct
             source
           , sap_transaction_date
           , transaction_month
           , pams_booking_id
           , galaxy_order_id
           , attraction
           , confirmation_commission_no
           , offer_code
           , age_group
           , invoice_amount_excl_gst
           , gst_amount
           , invoice_amount_incl_gst
           , ticket_validity_start_date
           , commission_payment_date
           , commission_payment_id
           , commission_payment_type
           , payment_mode
           , payment_amount
           , commission_type
           , commission_speed_type_key
           , gst_speed_type_key
           , theme_park
           , account_book_id
           , main_ta_id
           , offer_name
           , order_type
           , order_status
           , offer_quantity
           , offer_commission_amount_excl_gst
           , offer_comision_gst
           , offer_commission_amount_inc_gst
           , offer_price
           , commission_rate_per_offer_inc_gst
           , theme_park_name
           , customer_name
           , pams_customer_id
           , order_date_special_define
           , gst_rate
           , si_comm
           , si_flip
           
           , g_offer_no
           , g_fee_id
           , g_inure_time
           , g_trans_time
           , g_comments
           , g_redressbcinpcc
           , g_offer_description
           , g_package_flag
           , g_attractiongrouptype
           , g_voucheronly
           , g_bundlename
           , g_gst_indicator
           , g_sum_numofpaxreal
           , g_sum_product_qty
           , g_sum_fee_net_amount
           , g_sum_tax_amount
           , g_sum_commission_fee_amount
           , g_sum_commission_tax_amount
           , g_sum_offer_benefit_voucher_amount
           , g_sum_offer_benefit_voucher_tax
           , g_order_source_channel
           , g_trans_channel
           , g_trans_type
           , g_trans_status
           , g_rwsreferenceno
           , g_parkname
           , g_payment_mode
           , g_account_book_type
           
      from fc_ta_base
      where has_sap = 'Y') s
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
     , 'PSFT'                                as source_system              
     , cast(null as string)                  as sap_commission_invoice_no  
     , cast(null as string)                  as fliptopup_invoice_no       
     
from bme.bronze_raw_report_report_fixed_commission_support a
         left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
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
