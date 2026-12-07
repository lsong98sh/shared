-- ---------------------------------------------------------------------------
-- key      : S802
-- job      : pams_reports_attractions_sales_3.2
-- layer    : gold
-- variant  : new
-- target(s): parms.gold_report_bmereport_report_attractions_sales, parms.silver_job_sit_dws_attractions_sales_report_ta_tmp2, parms.gold_report_bmereport_report_attractions_sales_ta
-- baseline : dataworks-new/_parse/code/pams_reports_attractions_sales_3.2.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'cte_insert': 2, 'trunc': 12, 'star': 4, 'datefunc': 45, 'pipes': 0, 'decode': 0, 'decode_left': 0, 'wm_concat': 3, 'decimal': 0, 'hints': 0, 'nvl': 3}
-- ---------------------------------------------------------------------------
-- 列名对齐 : gold_report_bmereport_report_attractions_sales: 列数不匹配 n=83 契约=83(期望 82)，跳过; silver_job_sit_dws_attractions_sales_report_ta_tmp2: 57 列 1:1; gold_report_bmereport_report_attractions_sales_ta: 列数不匹配 n=56 契约=56(期望 55)，跳过
CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_attractions_sales USING DELTA AS
with rws_all as ( 
select NULLIF(f1.trans_time, '')                                                      as order_date_special_define 
     , case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end                                                                               as source
     , a.country                                                                      as country_of_residence
     , a.order_no                                                                     as pams_booking_id
     , case
           when trans_type in ('revalidation', 'return revalidation') and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end                                                                               as galaxy_order_id
     , case
           when a.trans_status = 'Complete'
               then 'Confirmed'
           when a.trans_status = 'Confirmed' and a.trans_type = 'refund'
               then 'Pending Refund'
           when a.trans_status = 'Confirmed' and a.trans_type in ('revalidation', 'return revalidation')
               then 'Pending order No.'
           else a.trans_status
    end                                                                               as order_status
     , NULLIF(substr(a.trans_time, 1, 10), '')                                        as order_date
     , substr(a.trans_time, 1, 4)                                                     as order_year
     , decode(substr(a.trans_time, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12', 'DEC')   as order_month
     , cast(
        cast((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd'),
                        to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )                                                                              as order_week
     , decode(weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
              'FRI', 5, 'SAT', 6, 'SUN')                                              as order_day
     , NULLIF(a.ValidFrom, '')                                                        as validity_start_date
     , substr(a.ValidFrom, 1, 4)                                                      as validity_start_year
     , decode(substr(a.ValidFrom, 6, 2), '01', 'Q1', '02', 'Q1', '03', 'Q1'
    , '04', 'Q2', '05', 'Q2', '06', 'Q2'
    , '07', 'Q3', '08', 'Q3', '09', 'Q3'
    , '10', 'Q4', '11', 'Q4', '12', 'Q4')                                             as validity_start_quarter
     , decode(substr(a.ValidFrom, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12', 'DEC')   as validity_start_month
     , cast(
        cast((datediff(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd'),
                        to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )                                                                              as validity_start_week 
     , decode(weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
              'FRI', 5, 'SAT', 6, 'SUN')                                              as validity_start_day
     , NULLIF(a.sessiontime, '')                                                      as show_time
     , a.ta_id                                                                        as pams_customer_id
     , a.galaxy_customer_id
     , a.company_name                                                                 as customer_name
     , a.category                                                                     as category_type
     , a.DICT_NAME_category_name                                                      as category_name
     , a.customer_group
     , a.dict_name_customer_group_name                                                as customer_group_name
     , a.sales_person                                                                 as account_manager
     , a.market                                                                       as ta_market
     , a.DICT_NAME_ta_market_name                                                     as ta_market_name
     , a.plucode                                                                      as plu
     , a.pludescription                                                               as plu_description
     , a.offer_identifier                                                             as offer_code
     , a.offer_description                                                            as item_description
     , a.agegroup                                                                     as age_group
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * case
          when a.sum_NumOfPaxReal > 0
              then a.calcu_offer_qty
          else a.sum_product_qty
           end                                                                        as quantity_ordered
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * case
          when a.sum_NumOfPaxReal > 0
              then a.calcu_offer_qty
          else a.sum_product_qty
           end                                                                        as quantity_issued
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * case
          when nvl(a.sum_NumOfPaxReal, 0) > 0 and a.sum_quantity_used > 0
              then a.calcu_offer_qty
          when nvl(a.sum_NumOfPaxReal, 0) > 0 and a.sum_quantity_used = 0
              then 0
          else a.sum_quantity_used
           end                                                                        as quantity_used
     , case
           when a.trans_type = 'refund'
               then 0
           else 1
           end
    *
       case
           when nvl(a.sum_NumOfPaxReal, 0) > 0 and a.sum_quantity_used > 0
               then 0
           when nvl(a.sum_NumOfPaxReal, 0) > 0 and a.sum_quantity_used = 0
               then a.calcu_offer_qty
           else (case
                     when a.sum_NumOfPaxReal > 0
                         then a.calcu_offer_qty
                     else a.sum_product_qty
                     end
               - a.sum_quantity_used
               )
           end                                                                        as ticket_balance
     , b.quantity                                                                     as no_of_tickets_expired
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.product_basic_price                                                           as unit_price
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.sum_fee_net_amount                                                            as total_amount_inc_gst
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    *
       (a.sum_fee_net_amount - a.sum_tax_amount)                                      as total_amount_exc_gst
     , case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end                                                                               as fixed_commission_amount_excl_gst
     , case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           else a.sum_commission_tax_amount
    end                                                                               as fixed_commission_gst
     , case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           else a.sum_commission_fee_amount
    end                                                                               as fixed_commission_inc_gst
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * (
           a.sum_fee_net_amount - a.sum_tax_amount
               - abs(a.sum_commission_fee_amount)
           )                                                                          as net_sales_revenue
     , a.commission_model
     , a.park                                                                         as theme_park
     , case
           when a.TicketType in ('Single Express', 'Unlimited Express', 'Voucher', 'Others')
               then 'MISC Products'
           else a.Day_Admission
    end                                                                               as Day_Admission
     , case
           when a.Package_Flag = 'Y'
               then a.pkg_TicketType
           else a.TicketType
    end                                                                               as ticket_type
     , datediff(to_date(substr(a.inure_time, 1, 10), 'yyyy-MM-dd'), to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd'),
                'dd')                                                                 as order_lead_time
     , case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end                                                       payment_mode
     , a.delivery_mode                                                                as delivery_method
     , NULLIF(a.payment_time, '')                                                     as payment_date
     , nvl(date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM'), '190001') as trans_month
     , a.main_ta_id
     , getdate()                                                                      as create_time
     , getdate()                                                                      as update_time
     , upper(substr(a.trans_type, 1, 1)) || substr(a.trans_type, 2)                   as order_type
     , nvl(a.ta_name, '-')                                                            as sub_customer_name
     , nvl(a.trans_order_customer_ta_id, '-')                                         as sub_customer_id
     , a.offer_name
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_qty                                                               as offer_quantity_ordered
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_qty                                                               as offer_quantity_issued
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_unit_price                                                        as offer_unit_price
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.sum_tax_amount                                                                as total_amount_gst
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * case
          when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
              then null
          else
              (
                  a.calcu_offer_qty * a.calcu_offer_unit_price
                      -
                  round
                  (
                          nvl(c.gst_rate, -1)
                              / (1 + nvl(c.gst_rate, -1)) 
                              * a.calcu_offer_qty * a.calcu_offer_unit_price
                      , 2
                  )
                  )
           end                                                                        as total_offer_amount_excl_gst
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * case
          when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
              then null
          else
              (
                  round
                  (
                          nvl(c.gst_rate, -1)
                              / (1 + nvl(c.gst_rate, -1)) 
                              * a.calcu_offer_qty * a.calcu_offer_unit_price
                      , 2
                  )
                  )
           end                                                                        as total_offer_gst_amount
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * case
          when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
              then null
          else
              (
                  a.calcu_offer_qty * a.calcu_offer_unit_price
                  )
           end                                                                        as total_offer_amount_incl_gst
     
     , case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then (d.sum_commission_fee_amount - d.sum_commission_tax_amount)
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end                                                                               as offer_commission_amount_excl_gst
     , case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then d.sum_commission_tax_amount
           else a.sum_commission_tax_amount
    end                                                                               as offer_commission_gst_amount
     , case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then d.sum_commission_fee_amount
           else a.sum_commission_fee_amount
    end                                                                               as offer_commission_amount_inc_gst
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * e.sum_fee_net_amount_exclude_voucher                                            as payment_amount_by_plu
     , a.card_type                                                                    as settlement_type
     , a.payment_reference_id
     , a.RwsReferenceNo                                                               as invoice_no
     , a.create_by                                                                    as created_by
     , a.create_by_role_name_list                                                     as user_role_for_created
     , a.approve_by                                                                   as process_by
     , a.approve_by_role_name_list                                                    as user_role_for_process
     , a.ta_reference_no
     , a.ParkName                                                                     as theme_park_name
     , concat(cast(cast(c.gst_rate * 100 as bigint) as int), '%')                                 as gst_rate 
     
from (select `order_no`, `offer_no`, `product_basic_price`, `fee_id`, `inure_time`, `trans_type`, `trans_channel`, `trans_status`, `comments`, `trans_time`, `payment_mode`, `payment_time`, `create_by`, `approve_by`, `trans_order_customer_ta_id`, `ta_name`, `main_ta_id`, `main_ta_name`, `country`, `offer_name`, `calcu_offer_qty`, `calcu_offer_unit_price`, `sum_product_qty`, `ticket_price`, `peoplesoft_ar_account_id`, `agent_ta_mapping_ta_id`, `ta_id`, `market`, `sales_person`, `company_name`, `customer_group`, `category`, `commission_model`, `galaxy_customer_id`, `gst_indicator`, `plucode`, `rwsreferenceno`, `pludescription`, `package_flag`, `sum_plu_benefit_voucher_amount`, `sum_plu_benefit_voucher_tax`, `park`, `parkname`, `sessiontime`, `validfrom`, `agegroup`, `day_admission`, `tickettype`, `pkg_tickettype`, `offer_identifier`, `offer_description`, `dict_name_category_name`, `dict_name_customer_group_name`, `dict_name_ta_market_name`, `order_source_channel`, `attractiongrouptype`, `voucheronly`, `bundlename`, `ta_reference_no`, `content_value`, `delivery_mode`, `create_by_role_name_list`, `approve_by_role_name_list`, `payment_reference_id`, `invoice_no`, `commission_type`, `commission_status_time`, `card_type`, `offer_price`, `offer_fee_net_amount`, `offer_tax_amount`, `offer_commission_fee_amount`, `offer_commission_tax_amount`, `sum_fee_net_amount`, `sum_tax_amount`, `sum_commission_fee_amount`, `sum_commission_tax_amount`, `ticket_quantity`, `sum_numofpaxreal`, `sum_quantity_used`, `product_no` from parms.silver_job_sit_dws_attractions_sales_report_rws_tmp6
      where order_no not in ('BME220318000005', 'BME220318000008')) a
         left join
     (select order_no
           , plu_code
           , sum(nvl(quantity, 0)) as quantity
      from parms.silver_job_sit_dws_gly_bme_report_ticket_expired
      where to_date(ticket_expired_date, 'yyyyMMdd') < getdate() group by order_no
             , plu_code) b
     on a.rwsreferenceno = b.order_no
         and a.plucode = b.plu_code
         left join
     (select order_No, max(gst_rate) / 100 gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) c
     ON a.order_No = c.order_no
         left join
     parms.silver_job_sit_dws_attractions_sales_sum_tmp4 d
     on a.order_no = d.order_no
         and a.offer_no = d.offer_no
         and nvl(a.fee_id, 0) = nvl(d.fee_id, 0) left join
     parms.silver_job_sit_dws_attractions_sales_sum_tmp6 e
     on a.order_no = e.order_no
         and a.plucode = e.plucode
         and a.ticket_price = e.ticket_price
         and nvl(a.fee_id, 0) = nvl(e.fee_id, 0) left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
                    ) f1
                   on a.order_No = f1.order_No

union all

select NULLIF(f1.trans_time, '')
     , case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end                                                                               as source
     , a.country                                                                      as country_of_residence
     , a.order_no                                                                     as pams_booking_id
     , case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end                                                                               as galaxy_order_id
     , case
           when a.trans_status = 'Complete'
               then 'Confirmed'
           when a.trans_status = 'Confirmed' and a.trans_type = 'refund'
               then 'Pending Refund'
           when a.trans_status = 'Confirmed' and a.trans_type = 'revalidation'
               then 'Pending order No.'
           else a.trans_status
    end                                                                               as order_status
     , NULLIF(substr(a.trans_time, 1, 10), '')                                        as order_date
     , substr(a.trans_time, 1, 4)                                                     as order_year
     , decode(substr(a.trans_time, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12', 'DEC')   as order_month
     , cast(
        cast((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd'),
                        to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )                                                                              as order_week
     , decode(weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
              'FRI', 5, 'SAT', 6, 'SUN')                                              as order_day
     , NULLIF('', '')                                                                 as validity_start_date
     , null                                                                           as validity_start_year
     , ''                                                                             as validity_start_quarter
     , ''                                                                             as validity_start_month
     , null                                                                           as validity_start_week
     , ''                                                                             as validity_start_day
     , NULLIF('', '')                                                                 as show_time
     , a.ta_id                                                                        as pams_customer_id
     , a.galaxy_customer_id
     , a.company_name                                                                 as customer_name
     , a.category                                                                     as category_type
     , a.DICT_NAME_category_name                                                      as category_name
     , a.customer_group
     , a.dict_name_customer_group_name                                                as customer_group_name
     , a.sales_person                                                                 as account_manager
     , a.market                                                                       as ta_market
     , a.DICT_NAME_ta_market_name                                                     as ta_market_name
     , a.coba_plu                                                                     as plu
     , a.plu_desc                                                                     as plu_description
     , ''                                                                             as offer_code
     , ''                                                                             as item_description
     , ''                                                                             as age_group
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count)                                                           as quantity_ordered
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count)                                                           as quantity_issued
     , null                                                                           as quantity_used
     , null                                                                           as ticket_balance
     , null                                                                           as no_of_tickets_expired
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.delivery_unit_amount                                                          as unit_price
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_total_amount)                                                    as total_amount_inc_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * (
           sum(a.delivery_total_amount)
               -
           sum(
                   round
                   (
                           nvl(c.gst_rate, -1)
                               / (1 + nvl(c.gst_rate, -1)) 
                               * a.delivery_unit_amount
                       , 2
                   )
                       * a.delivery_count
           )
           )
                                                                                      as total_amount_exc_gst
     , 0                                                                              as fixed_commission_amount_excl_gst
     , 0                                                                              as fixed_commission_gst
     , 0                                                                              as fixed_commission_inc_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * (
           sum(a.delivery_total_amount)
               -
           sum(
                   round
                   (
                           nvl(c.gst_rate, -1)
                               / (1 + nvl(c.gst_rate, -1)) 
                               * a.delivery_unit_amount
                       , 2
                   )
                       * a.delivery_count
           )
           )                                                                          as net_sales_revenue
     , a.commissionable_TA                                                            as commission_model
     , ''                                                                             as theme_park
     , 'MISC Products'                                                                as Day_Admission
     , 'Others'                                                                       as ticket_type
     , null                                                                           as order_lead_time
     , case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end                                                       payment_mode

     , a.delivery_mode                                                                as delivery_method
     , NULLIF(a.payment_time, '')                                                     as payment_date
     , nvl(date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM'), '190001') as trans_month
     , a.main_ta_id
     , getdate()                                                                      as create_time
     , getdate()                                                                      as update_time
     , upper(substr(a.trans_type, 1, 1)) || substr(a.trans_type, 2)                   as order_type
     , nvl(a.ta_name, '-')                                                            as sub_customer_name
     , nvl(a.trans_order_customer_ta_id, '-')                                         as sub_customer_id
     , 'BOCA'                                                                         as offer_name
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count)                                                           as offer_quantity_ordered
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count)                                                           as offer_quantity_issued
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.delivery_unit_amount                                                          as offer_unit_price
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(
               round
               (
                       nvl(c.gst_rate, -1)
                           / (1 + nvl(c.gst_rate, -1)) 
                           * a.delivery_unit_amount
                   , 2
               )
                   * a.delivery_count
      )                                                                               as total_amount_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * (
           sum(a.delivery_total_amount)
               -
           sum(
                   round
                   (
                           nvl(c.gst_rate, -1)
                               / (1 + nvl(c.gst_rate, -1)) 
                               * a.delivery_unit_amount
                       , 2
                   )
                       * a.delivery_count
           )
           )
                                                                                      as total_offer_amount_excl_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       sum(
               round
               (
                       nvl(c.gst_rate, -1)
                           / (1 + nvl(c.gst_rate, -1)) 
                           * a.delivery_unit_amount
                   , 2
               )
                   * a.delivery_count
       )                                                                              as total_offer_gst_amount
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_total_amount)                                                    as total_offer_amount_incl_gst
     , 0                                                                              as offer_commission_amount_excl_gst
     , 0                                                                              as offer_commission_gst_amount
     , 0                                                                              as offer_commission_amount_inc_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_total_amount)                                                    as payment_amount_by_plu
     , a.card_type                                                                    as settlement_type
     , a.payment_reference_id
     , a.RwsReferenceNo                                                               as invoice_no
     , ''                                                                             as created_by
     , ''                                                                             as user_role_for_created
     , ''                                                                             as process_by
     , ''                                                                             as user_role_for_process
     , ''                                                                             as ta_reference_no
     , ''                                                                             as theme_park_name
     , concat(cast(cast(c.gst_rate * 100 as bigint) as int), '%')                                 gst_rate
     
from parms.silver_job_sit_dws_boca_fee_tmp a
         left join
     (select order_No, max(gst_rate) / 100 gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) c
     ON a.order_No = c.order_no
         left join
     (select distinct order_No, trans_time
      from bme.bronze_raw_transaction_trans_order
      ) f1
     on a.order_NO = f1.order_No
where a.coba_plu is not null
  and a.delivery_unit_amount is not null
  and a.delivery_count is not null
  and a.delivery_total_amount is not null
  and a.trans_type <> 'refund' group by f1.trans_time
       , a.ORDER_SOURCE_CHANNEL
       , a.trans_channel
       , a.country
       , a.order_no
       , a.trans_type
       , a.trans_status
       , a.comments
       , a.RwsReferenceNo
       , substr(a.trans_time, 1, 10)
       , substr(a.trans_time, 1, 4)
       , substr(a.trans_time, 6, 2)
       , a.ta_id
       , a.galaxy_customer_id
       , a.company_name
       , a.category
       , a.commissionable_TA
       , a.DICT_NAME_category_name
       , a.customer_group
       , a.dict_name_customer_group_name
       , a.coba_plu
       , a.sales_person
       , a.market
       , a.DICT_NAME_ta_market_name
       , a.card_type
       , a.plu_desc
       , a.payment_reference_id
       , a.delivery_unit_amount
       , case
             when a.payment_mode = 'eWallet'
                 then 'Prepayment'
             else a.payment_mode end

       , a.delivery_mode
       , a.payment_time
       , date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
       , a.main_ta_id
       , a.ta_name
       , a.trans_order_customer_ta_id
       , concat(cast(cast(c.gst_rate * 100 as bigint) as int), '%')
       
) 
, rws_sys as ( 
    select r.`order_date_special_define`, r.`source`, r.`country_of_residence`, r.`pams_booking_id`, r.`galaxy_order_id`, r.`order_status`, r.`order_date`, r.`order_year`, r.`order_month`, r.`order_week`, r.`order_day`, r.`validity_start_date`, r.`validity_start_year`, r.`validity_start_quarter`, r.`validity_start_month`, r.`validity_start_week`, r.`validity_start_day`, r.`show_time`, r.`pams_customer_id`, r.`galaxy_customer_id`, r.`customer_name`, r.`category_type`, r.`category_name`, r.`customer_group`, r.`customer_group_name`, r.`account_manager`, r.`ta_market`, r.`ta_market_name`, r.`plu`, r.`plu_description`, r.`offer_code`, r.`item_description`, r.`age_group`, r.`quantity_ordered`, r.`quantity_issued`, r.`quantity_used`, r.`ticket_balance`, r.`no_of_tickets_expired`, r.`unit_price`, r.`total_amount_inc_gst`, r.`total_amount_exc_gst`, r.`fixed_commission_amount_excl_gst`, r.`fixed_commission_gst`, r.`fixed_commission_inc_gst`, r.`net_sales_revenue`, r.`commission_model`, r.`theme_park`, r.`Day_Admission`, r.`ticket_type`, r.`order_lead_time`, r.`payment_mode`, r.`delivery_method`, r.`payment_date`, r.`trans_month`, r.`main_ta_id`, r.`create_time`, r.`update_time`, r.`order_type`, r.`sub_customer_name`, r.`sub_customer_id`, r.`offer_name`, r.`offer_quantity_ordered`, r.`offer_quantity_issued`, r.`offer_unit_price`, r.`total_amount_gst`, r.`total_offer_amount_excl_gst`, r.`total_offer_gst_amount`, r.`total_offer_amount_incl_gst`, r.`offer_commission_amount_excl_gst`, r.`offer_commission_gst_amount`, r.`offer_commission_amount_inc_gst`, r.`payment_amount_by_plu`, r.`settlement_type`, r.`payment_reference_id`, r.`invoice_no`, r.`created_by`, r.`user_role_for_created`, r.`process_by`, r.`user_role_for_process`, r.`ta_reference_no`, r.`theme_park_name`, r.`gst_rate`
         , o.has_psft
         , o.has_sap
    from rws_all r
             left join parms.silver_job_sit_fct_order_fin_system o
                       on o.reference_no = r.pams_booking_id )
select r.order_date_special_define, r.source, r.country_of_residence, r.pams_booking_id, r.galaxy_order_id
     , r.order_status, r.order_date, r.order_year, r.order_month, r.order_week, r.order_day
     , r.validity_start_date, r.validity_start_year, r.validity_start_quarter, r.validity_start_month
     , r.validity_start_week, r.validity_start_day, r.show_time
     , r.pams_customer_id, r.galaxy_customer_id, r.customer_name, r.category_type, r.category_name
     , r.customer_group, r.customer_group_name, r.account_manager, r.ta_market, r.ta_market_name
     , r.plu, r.plu_description, r.offer_code, r.item_description, r.age_group
     , r.quantity_ordered, r.quantity_issued, r.quantity_used, r.ticket_balance, r.no_of_tickets_expired
     , r.unit_price, r.total_amount_inc_gst, r.total_amount_exc_gst
     , r.fixed_commission_amount_excl_gst, r.fixed_commission_gst, r.fixed_commission_inc_gst, r.net_sales_revenue
     , r.commission_model, r.theme_park, r.day_admission, r.ticket_type, r.order_lead_time
     , r.payment_mode, r.delivery_method, r.payment_date, r.trans_month, r.main_ta_id
     , r.create_time, r.update_time, r.order_type, r.sub_customer_name, r.sub_customer_id, r.offer_name
     , r.offer_quantity_ordered, r.offer_quantity_issued, r.offer_unit_price, r.total_amount_gst
     , r.total_offer_amount_excl_gst, r.total_offer_gst_amount, r.total_offer_amount_incl_gst
     , r.offer_commission_amount_excl_gst, r.offer_commission_gst_amount, r.offer_commission_amount_inc_gst
     , r.payment_amount_by_plu, r.settlement_type, r.payment_reference_id, r.invoice_no
     , r.created_by, r.user_role_for_created, r.process_by, r.user_role_for_process
     , r.ta_reference_no, r.theme_park_name, r.gst_rate
     , 'PSFT'                                                                         as source_system 
     
from rws_sys r
where r.has_psft = 'Y' 
union all

select r.order_date_special_define, r.source, r.country_of_residence, r.pams_booking_id, r.galaxy_order_id
     , r.order_status, r.order_date, r.order_year, r.order_month, r.order_week, r.order_day
     , r.validity_start_date, r.validity_start_year, r.validity_start_quarter, r.validity_start_month
     , r.validity_start_week, r.validity_start_day, r.show_time
     , r.pams_customer_id, r.galaxy_customer_id, r.customer_name, r.category_type, r.category_name
     , r.customer_group, r.customer_group_name, r.account_manager, r.ta_market, r.ta_market_name
     , r.plu, r.plu_description, r.offer_code, r.item_description, r.age_group
     , r.quantity_ordered, r.quantity_issued, r.quantity_used, r.ticket_balance, r.no_of_tickets_expired
     , r.unit_price, r.total_amount_inc_gst, r.total_amount_exc_gst
     , r.fixed_commission_amount_excl_gst, r.fixed_commission_gst, r.fixed_commission_inc_gst, r.net_sales_revenue
     , r.commission_model, r.theme_park, r.day_admission, r.ticket_type, r.order_lead_time
     , r.payment_mode, r.delivery_method, r.payment_date, r.trans_month, r.main_ta_id
     , r.create_time, r.update_time, r.order_type, r.sub_customer_name, r.sub_customer_id, r.offer_name
     , r.offer_quantity_ordered, r.offer_quantity_issued, r.offer_unit_price, r.total_amount_gst
     , r.total_offer_amount_excl_gst, r.total_offer_gst_amount, r.total_offer_amount_incl_gst
     , r.offer_commission_amount_excl_gst, r.offer_commission_gst_amount, r.offer_commission_amount_inc_gst
     , r.payment_amount_by_plu, r.settlement_type, r.payment_reference_id, r.invoice_no
     , r.created_by, r.user_role_for_created, r.process_by, r.user_role_for_process
     , r.ta_reference_no, r.theme_park_name, r.gst_rate
     , 'SAP'                                                                          as source_system 
     
from rws_sys r
where r.has_sap = 'Y';

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_report_ta_tmp2 USING DELTA AS
with ta_all as ( 
select f1.trans_time                                                                  as order_date_special_define 
     , case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end                                                                               as source
     , a.country                                                                      as country_of_residence
     , a.order_no                                                                     as pams_booking_id
     , case
           when trans_type in ('revalidation', 'return revalidation') and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end                                                                               as galaxy_order_id
     , case
           when a.trans_status = 'Complete'
               then 'Confirmed'
           when a.trans_status = 'Confirmed' and a.trans_type = 'refund'
               then 'Pending Refund'
           when a.trans_status = 'Confirmed' and a.trans_type in ('revalidation', 'return revalidation')
               then 'Pending order No.'
           else a.trans_status
    end                                                                               as order_status
     , substr(a.trans_time, 1, 10)                                                    as order_date
     , substr(a.trans_time, 1, 4)                                                     as order_year
     , decode(substr(a.trans_time, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12', 'DEC')   as order_month
     , cast(
        cast((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd'),
                        to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )                                                                              as order_week
     , decode(weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
              'FRI', 5, 'SAT', 6, 'SUN')                                              as order_day
     , a.ValidFrom                                                                    as validity_start_date
     , substr(a.ValidFrom, 1, 4)                                                      as validity_start_year
     , decode(substr(a.ValidFrom, 6, 2), '01', 'Q1', '02', 'Q1', '03', 'Q1'
    , '04', 'Q2', '05', 'Q2', '06', 'Q2'
    , '07', 'Q3', '08', 'Q3', '09', 'Q3'
    , '10', 'Q4', '11', 'Q4', '12', 'Q4')                                             as validity_start_quarter
     , decode(substr(a.ValidFrom, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12', 'DEC')   as validity_start_month
     , cast(
        cast((datediff(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd'),
                        to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )                                                                              as validity_start_week
     , decode(weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
              'FRI', 5, 'SAT', 6, 'SUN')                                              as validity_start_day
     , a.sessiontime                                                                  as show_time
     , a.offer_identifier                                                             as offer_code
     , a.agegroup                                                                     as age_group
     , a.park                                                                         as theme_park
     , ''                                                                             as Day_Admission
     , ''                                                                             as ticket_type
     , case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end                                                       payment_mode

     , a.delivery_mode                                                                as delivery_method
     , a.payment_time                                                                 as payment_date
     , nvl(date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM'), '190001') as trans_month
     , a.main_ta_id
     , getdate()                                                                      as create_time
     , getdate()                                                                      as update_time
     , a.trans_type                                                                   as order_type
     , a.ta_name                                                                      as sub_customer_name
     , a.trans_order_customer_ta_id                                                   as sub_customer_id
     , a.offer_name
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_qty                                                               as offer_quantity_ordered
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_qty                                                               as offer_quantity_issued
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_unit_price                                                        as offer_unit_price
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    *
       (
           a.calcu_offer_qty * a.calcu_offer_unit_price
               -
           round
           (
                   nvl(e.gst_rate, -1)
                       / (1 + nvl(e.gst_rate, -1)) 
                       * a.calcu_offer_qty * a.calcu_offer_unit_price
               , 2
           )
           )                                                                          as total_offer_amount_excl_gst
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    *
       (
           round
           (
                   nvl(e.gst_rate, -1)
                       / (1 + nvl(e.gst_rate, -1)) 
                       * a.calcu_offer_qty * a.calcu_offer_unit_price
               , 2
           )
           )                                                                          as total_offer_gst_amount
     , case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    *
       (
           a.calcu_offer_qty * a.calcu_offer_unit_price
           )                                                                          as total_offer_amount_incl_gst
     , case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then (b.sum_commission_fee_amount - b.sum_commission_tax_amount)
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end                                                                               as offer_commission_amount_excl_gst
     , case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then b.sum_commission_tax_amount
           else a.sum_commission_tax_amount
    end                                                                               as offer_commission_gst_amount 
     , case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then b.sum_commission_fee_amount
           else a.sum_commission_fee_amount
    end                                                                               as offer_commission_amount_inc_gst
     , a.card_type                                                                    as settlement_type
     , a.payment_reference_id
     , a.RwsReferenceNo                                                               as invoice_no
     , a.create_by                                                                    as created_by 
     , a.create_by_role_name_list                                                     as user_role_for_created
     , a.approve_by                                                                   as process_by
     , a.approve_by_role_name_list                                                    as user_role_for_process
     , a.ta_reference_no
     , a.ParkName                                                                     as theme_park_name
     , a.company_name                                                                 as customer_name
     , a.ta_id                                                                        as pams_customer_id
     , concat(cast(cast(e.gst_rate * 100 as bigint) as int), '%')                                 gst_rate
     , a.product_No
     
from (select `order_no`, `offer_no`, `fee_id`, `trans_type`, `trans_channel`, `trans_status`, `comments`, `trans_time`, `payment_mode`, `payment_time`, `create_by`, `approve_by`, `ta_id`, `company_name`, `trans_order_customer_ta_id`, `ta_name`, `main_ta_id`, `country`, `offer_name`, `calcu_offer_qty`, `calcu_offer_unit_price`, `sum_numofpaxreal`, `sum_product_qty`, `gst_indicator`, `rwsreferenceno`, `package_flag`, `park`, `parkname`, `sessiontime`, `validfrom`, `agegroup`, `offer_identifier`, `ta_reference_no`, `delivery_mode`, `create_by_role_name_list`, `approve_by_role_name_list`, `payment_reference_id`, `order_source_channel`, `attractiongrouptype`, `voucheronly`, `bundlename`, `invoice_no`, `card_type`, `offer_fee_net_amount`, `offer_tax_amount`, `sum_commission_fee_amount`, `sum_commission_tax_amount`, `product_no` from parms.silver_job_sit_dws_attractions_sales_report_ta_tmp
      where order_no not in ('BME220318000005', 'BME220318000008')) a
         left join
     parms.silver_job_sit_dws_attractions_sales_sum_tmp4 b
     on a.order_no = b.order_no
         and a.offer_no = b.offer_no
         and nvl(a.fee_id, 0) = nvl(b.fee_id, 0) left join
     parms.silver_job_sit_dws_attractions_sales_sum_tmp5 c
     on a.order_no = c.order_no
         and nvl(a.fee_id, 0) = nvl(c.fee_id, 0) left join
     parms.silver_job_sit_dws_attractions_sales_sum_tmp8 d
     on a.order_no = d.order_no
         and a.offer_no = d.offer_no
         and nvl(a.agegroup, 0) = nvl(d.agegroup, 0)
         and nvl(a.park, 0) = nvl(d.park, 0)
         and nvl(a.fee_id, 0) = nvl(d.fee_id, 0) left join
     (select order_No, max(gst_rate) / 100 gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) e
     ON a.order_No = e.order_no
         left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
                    ) f1
                   on a.order_No = f1.order_No

union all

select f1.trans_time
     , case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end                                                                               as source
     , a.country                                                                      as country_of_residence
     , a.order_no                                                                     as pams_booking_id
     , case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end                                                                               as galaxy_order_id
     , case
           when a.trans_status = 'Complete'
               then 'Confirmed'
           when a.trans_status = 'Confirmed' and a.trans_type = 'refund'
               then 'Pending Refund'
           when a.trans_status = 'Confirmed' and a.trans_type = 'revalidation'
               then 'Pending order No.'
           else a.trans_status
    end                                                                               as order_status
     , substr(a.trans_time, 1, 10)                                                    as order_date
     , substr(a.trans_time, 1, 4)                                                     as order_year
     , decode(substr(a.trans_time, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12', 'DEC')   as order_month
     , cast(
        cast((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd'),
                        to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )                                                                              as order_week
     , decode(weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
              'FRI', 5, 'SAT', 6, 'SUN')                                              as order_day
     , ''                                                                             as validity_start_date
     , null                                                                           as validity_start_year
     , ''                                                                             as validity_start_quarter
     , ''                                                                             as validity_start_month
     , null                                                                           as validity_start_week
     , ''                                                                             as validity_start_day
     , ''                                                                             as show_time
     , ''                                                                             as offer_code
     , ''                                                                             as age_group
     , ''                                                                             as theme_park
     , ''                                                                             as Day_Admission
     , ''                                                                             as ticket_type
     , case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end                                                       payment_mode
     , a.delivery_mode                                                                as delivery_method
     , a.payment_time                                                                 as payment_date
     , nvl(date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM'), '190001') as trans_month
     , a.main_ta_id
     , getdate()                                                                      as create_time
     , getdate()                                                                      as update_time
     , a.trans_type                                                                   as order_type
     , a.ta_name                                                                      as sub_customer_name
     , a.trans_order_customer_ta_id                                                   as sub_customer_id
     , 'BOCA'                                                                         as offer_name
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count)                                                           as offer_quantity_ordered
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count)                                                           as offer_quantity_issued
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.delivery_unit_amount                                                          as offer_unit_price
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * (
           sum(a.delivery_total_amount)
               -
           sum(
                   round
                   (
                           nvl(c.gst_rate, -1)
                               / (1 + nvl(c.gst_rate, -1)) 
                               * a.delivery_unit_amount
                       , 2
                   )
                       * a.delivery_count
           )
           )
                                                                                      as total_offer_amount_excl_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       sum(
               round
               (
                       nvl(c.gst_rate, -1)
                           / (1 + nvl(c.gst_rate, -1)) 
                           * a.delivery_unit_amount
                   , 2
               )
                   * a.delivery_count
       )                                                                              as total_offer_gst_amount
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_total_amount)                                                    as total_offer_amount_incl_gst
     , 0                                                                              as offer_commission_amount_excl_gst
     , 0                                                                              as offer_commission_gst_amount
     , 0                                                                              as offer_commission_amount_inc_gst
     , a.card_type                                                                    as settlement_type
     , a.payment_reference_id
     , a.RwsReferenceNo                                                               as invoice_no
     , ''                                                                             as create_by
     , ''                                                                             as user_role_for_created
     , ''                                                                             as process_by
     , ''                                                                             as user_role_for_process
     , ''                                                                             as ta_reference_no
     , ''                                                                             as theme_park_name
     , a.company_name                                                                 as customer_name
     , a.ta_id                                                                        as pams_customer_id
     , concat(cast(cast(c.gst_rate * 100 as bigint) as int), '%')                                 gst_rate
     , null                                                                              product_no
     
from parms.silver_job_sit_dws_boca_fee_tmp a
         left join
     (select order_No, max(gst_rate) / 100 gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) c
     ON a.order_No = c.order_No
         left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
                    ) f1
                   on a.order_No = f1.order_No
where a.coba_plu is not null
  and a.delivery_unit_amount is not null
  and a.delivery_count is not null
  and a.delivery_total_amount is not null
  and a.trans_type <> 'refund' group by f1.trans_time
       , a.ORDER_SOURCE_CHANNEL
       , a.trans_channel
       , a.country
       , a.order_no
       , a.trans_type
       , a.trans_status
       , a.comments
       , a.RwsReferenceNo
       , substr(a.trans_time, 1, 10)
       , substr(a.trans_time, 1, 4)
       , substr(a.trans_time, 6, 2)
       , case
             when a.payment_mode = 'eWallet'
                 then 'Prepayment'
             else a.payment_mode end
       , a.delivery_mode
       , a.payment_time
       , date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
       , a.main_ta_id
       , a.ta_name
       , a.card_type
       , a.payment_reference_id
       , a.trans_order_customer_ta_id
       , a.company_name
       , a.ta_id
       , a.delivery_unit_amount
       , concat(cast(cast(c.gst_rate * 100 as bigint) as int), '%')
       
) 
, ta_sys as ( 
    select t.`order_date_special_define`, t.`source`, t.`country_of_residence`, t.`pams_booking_id`, t.`galaxy_order_id`, t.`order_status`, t.`order_date`, t.`order_year`, t.`order_month`, t.`order_week`, t.`order_day`, t.`validity_start_date`, t.`validity_start_year`, t.`validity_start_quarter`, t.`validity_start_month`, t.`validity_start_week`, t.`validity_start_day`, t.`show_time`, t.`offer_code`, t.`age_group`, t.`theme_park`, t.`Day_Admission`, t.`ticket_type`, t.`payment_mode`, t.`delivery_method`, t.`payment_date`, t.`trans_month`, t.`main_ta_id`, t.`create_time`, t.`update_time`, t.`order_type`, t.`sub_customer_name`, t.`sub_customer_id`, t.`offer_name`, t.`offer_quantity_ordered`, t.`offer_quantity_issued`, t.`offer_unit_price`, t.`total_offer_amount_excl_gst`, t.`total_offer_gst_amount`, t.`total_offer_amount_incl_gst`, t.`offer_commission_amount_excl_gst`, t.`offer_commission_gst_amount`, t.`offer_commission_amount_inc_gst`, t.`settlement_type`, t.`payment_reference_id`, t.`invoice_no`, t.`created_by`, t.`user_role_for_created`, t.`process_by`, t.`user_role_for_process`, t.`ta_reference_no`, t.`theme_park_name`, t.`customer_name`, t.`pams_customer_id`, t.`gst_rate`, t.`product_No`
         , o.has_psft
         , o.has_sap
    from ta_all t
             left join parms.silver_job_sit_fct_order_fin_system o
                       on o.reference_no = t.pams_booking_id )
select
  r.order_date_special_define AS `order_date_special_define`,
  r.source AS `source`,
  r.country_of_residence AS `country_of_residence`,
  r.pams_booking_id AS `pams_booking_id`,
  r.galaxy_order_id AS `galaxy_order_id`,
  r.order_status AS `order_status`,
  r.order_date AS `order_date`,
  r.order_year AS `order_year`,
  r.order_month AS `order_month`,
  r.order_week AS `order_week`,
  r.order_day AS `order_day`,
  r.validity_start_date AS `validity_start_date`,
  r.validity_start_year AS `validity_start_year`,
  r.validity_start_quarter AS `validity_start_quarter`,
  r.validity_start_month AS `validity_start_month`,
  r.validity_start_week AS `validity_start_week`,
  r.validity_start_day AS `validity_start_day`,
  r.show_time AS `show_time`,
  r.offer_code AS `offer_code`,
  r.age_group AS `age_group`,
  r.theme_park AS `theme_park`,
  r.day_admission AS `day_admission`,
  r.ticket_type AS `ticket_type`,
  r.payment_mode AS `payment_mode`,
  r.delivery_method AS `delivery_method`,
  r.payment_date AS `payment_date`,
  r.trans_month AS `trans_month`,
  r.main_ta_id AS `main_ta_id`,
  r.create_time AS `create_time`,
  r.update_time AS `update_time`,
  r.order_type AS `order_type`,
  r.sub_customer_name AS `sub_customer_name`,
  r.sub_customer_id AS `sub_customer_id`,
  r.offer_name AS `offer_name`,
  r.offer_quantity_ordered AS `offer_quantity_ordered`,
  r.offer_quantity_issued AS `offer_quantity_issued`,
  r.offer_unit_price AS `offer_unit_price`,
  r.total_offer_amount_excl_gst AS `total_offer_amount_excl_gst`,
  r.total_offer_gst_amount AS `total_offer_gst_amount`,
  r.total_offer_amount_incl_gst AS `total_offer_amount_incl_gst`,
  r.offer_commission_amount_excl_gst AS `offer_commission_amount_excl_gst`,
  r.offer_commission_gst_amount AS `offer_commission_gst_amount`,
  r.offer_commission_amount_inc_gst AS `offer_commission_amount_inc_gst`,
  r.settlement_type AS `settlement_type`,
  r.payment_reference_id AS `payment_reference_id`,
  r.invoice_no AS `invoice_no`,
  r.created_by AS `created_by`,
  r.user_role_for_created AS `user_role_for_created`,
  r.process_by AS `process_by`,
  r.user_role_for_process AS `user_role_for_process`,
  r.ta_reference_no AS `ta_reference_no`,
  r.theme_park_name AS `theme_park_name`,
  r.customer_name AS `customer_name`,
  r.pams_customer_id AS `pams_customer_id`,
  r.gst_rate AS `gst_rate`,
  r.product_no AS `product_no`,
  'PSFT' AS `source_system`
from ta_sys r
where r.has_psft = 'Y' 
union all

select
  r.order_date_special_define AS `order_date_special_define`,
  r.source AS `source`,
  r.country_of_residence AS `country_of_residence`,
  r.pams_booking_id AS `pams_booking_id`,
  r.galaxy_order_id AS `galaxy_order_id`,
  r.order_status AS `order_status`,
  r.order_date AS `order_date`,
  r.order_year AS `order_year`,
  r.order_month AS `order_month`,
  r.order_week AS `order_week`,
  r.order_day AS `order_day`,
  r.validity_start_date AS `validity_start_date`,
  r.validity_start_year AS `validity_start_year`,
  r.validity_start_quarter AS `validity_start_quarter`,
  r.validity_start_month AS `validity_start_month`,
  r.validity_start_week AS `validity_start_week`,
  r.validity_start_day AS `validity_start_day`,
  r.show_time AS `show_time`,
  r.offer_code AS `offer_code`,
  r.age_group AS `age_group`,
  r.theme_park AS `theme_park`,
  r.day_admission AS `day_admission`,
  r.ticket_type AS `ticket_type`,
  r.payment_mode AS `payment_mode`,
  r.delivery_method AS `delivery_method`,
  r.payment_date AS `payment_date`,
  r.trans_month AS `trans_month`,
  r.main_ta_id AS `main_ta_id`,
  r.create_time AS `create_time`,
  r.update_time AS `update_time`,
  r.order_type AS `order_type`,
  r.sub_customer_name AS `sub_customer_name`,
  r.sub_customer_id AS `sub_customer_id`,
  r.offer_name AS `offer_name`,
  r.offer_quantity_ordered AS `offer_quantity_ordered`,
  r.offer_quantity_issued AS `offer_quantity_issued`,
  r.offer_unit_price AS `offer_unit_price`,
  r.total_offer_amount_excl_gst AS `total_offer_amount_excl_gst`,
  r.total_offer_gst_amount AS `total_offer_gst_amount`,
  r.total_offer_amount_incl_gst AS `total_offer_amount_incl_gst`,
  r.offer_commission_amount_excl_gst AS `offer_commission_amount_excl_gst`,
  r.offer_commission_gst_amount AS `offer_commission_gst_amount`,
  r.offer_commission_amount_inc_gst AS `offer_commission_amount_inc_gst`,
  r.settlement_type AS `settlement_type`,
  r.payment_reference_id AS `payment_reference_id`,
  r.invoice_no AS `invoice_no`,
  r.created_by AS `created_by`,
  r.user_role_for_created AS `user_role_for_created`,
  r.process_by AS `process_by`,
  r.user_role_for_process AS `user_role_for_process`,
  r.ta_reference_no AS `ta_reference_no`,
  r.theme_park_name AS `theme_park_name`,
  r.customer_name AS `customer_name`,
  r.pams_customer_id AS `pams_customer_id`,
  r.gst_rate AS `gst_rate`,
  r.product_no AS `product_no`,
  'SAP' AS `source_system`
from ta_sys r
where r.has_sap = 'Y';

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_attractions_sales_ta USING DELTA AS
select NULLIF(order_date_special_define, ''),
       source,
       country_of_residence,
       pams_booking_id,
       galaxy_order_id,
       order_status,
       NULLIF(order_date, ''),
       order_year,
       order_month,
       order_week,
       order_day,
       NULLIF(validity_start_date, ''),
       validity_start_year,
       validity_start_quarter,
       validity_start_month,
       validity_start_week,
       validity_start_day,
       NULLIF(show_time, ''),
       offer_code,
       age_group,
       theme_park,
       day_admission,
       ticket_type,
       payment_mode,
       delivery_method,
       NULLIF(payment_date, ''),
       trans_month,
       main_ta_id,
       NULLIF(create_time, ''),
       NULLIF(update_time, ''),
       order_type,
       sub_customer_name,
       sub_customer_id,
       offer_name,
       offer_quantity_ordered,
       offer_quantity_issued,
       offer_unit_price,
       total_offer_amount_excl_gst,
       total_offer_gst_amount,
       total_offer_amount_incl_gst,
       offer_commission_amount_excl_gst,
       offer_commission_gst_amount,
       offer_commission_amount_inc_gst,
       settlement_type,
       payment_reference_id,
       invoice_no,
       created_by,
       user_role_for_created,
       process_by,
       user_role_for_process,
       ta_reference_no,
       substr(theme_park_name, 1, 127) theme_park_name,
       customer_name,
       pams_customer_id,
       gst_rate,
       source_system
from (select order_date_special_define,
             source,
             country_of_residence,
             pams_booking_id,
             galaxy_order_id,
             order_status,
             order_date,
             order_year,
             order_month,
             order_week,
             order_day,
             validity_start_date,
             validity_start_year,
             validity_start_quarter,
             validity_start_month,
             validity_start_week,
             validity_start_day,
             show_time,
             offer_code,
             replace(concat_ws(',', sort_array(collect_list(age_group))), '|', '')   age_group,
             concat_ws(',', sort_array(collect_list(theme_park)))                    theme_park,
             day_admission,
             ticket_type,
             payment_mode,
             delivery_method,
             payment_date,
             trans_month,
             main_ta_id,
             create_time,
             update_time,
             order_type,
             sub_customer_name,
             sub_customer_id,
             offer_name,
             offer_quantity_ordered,
             offer_quantity_issued,
             offer_unit_price,
             total_offer_amount_excl_gst,
             total_offer_gst_amount,
             total_offer_amount_incl_gst,
             sum(coalesce(offer_commission_amount_excl_gst, 0)) offer_commission_amount_excl_gst,
             sum(coalesce(offer_commission_gst_amount, 0))      offer_commission_gst_amount,
             sum(coalesce(offer_commission_amount_inc_gst, 0))  offer_commission_amount_inc_gst,
             settlement_type,
             payment_reference_id,
             invoice_no,
             created_by,
             user_role_for_created,
             process_by,
             user_role_for_process,
             ta_reference_no,
             concat_ws(',', sort_array(collect_list(theme_park_name)))               theme_park_name,
             customer_name,
             pams_customer_id,
             gst_rate,
             product_No,
             source_system
      from parms.silver_job_sit_dws_attractions_sales_report_ta_tmp2
      group by order_date_special_define,
               source,
               country_of_residence,
               pams_booking_id,
               galaxy_order_id,
               order_status,
               order_date,
               order_year,
               order_month,
               order_week,
               order_day,
               validity_start_date,
               validity_start_year,
               validity_start_quarter,
               validity_start_month,
               validity_start_week,
               validity_start_day,
               show_time,
               offer_code,
               
               day_admission,
               ticket_type,
               payment_mode,
               delivery_method,
               payment_date,
               trans_month,
               main_ta_id,
               create_time,
               update_time,
               order_type,
               sub_customer_name,
               sub_customer_id,
               offer_name,
               offer_quantity_ordered,
               offer_quantity_issued,
               offer_unit_price,
               total_offer_amount_excl_gst,
               total_offer_gst_amount,
               total_offer_amount_incl_gst,
               settlement_type,
               payment_reference_id,
               invoice_no,
               created_by,
               user_role_for_created,
               process_by,
               user_role_for_process,
               ta_reference_no,
               
               customer_name,
               pams_customer_id,
               gst_rate,
               product_No,
               source_system) a1;
