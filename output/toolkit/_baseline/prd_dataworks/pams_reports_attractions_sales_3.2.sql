--*****************************************
-- pams_reports_attractions_sales_3.2
--*****************************************

--report4, 4-1
insert
overwrite table rws_pams_report_prd.dws_Attractions_Sales_Report_RWS partition (ds)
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
        trunc((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-mm-dd'),
                        to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd'))) / 7)
            +
        case
            when weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )                                                                              as order_week
     , decode(weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-mm-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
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
        trunc((datediff(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-mm-dd'),
                        to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-mm-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-mm-dd'))) / 7)
            +
        case
            when weekday(to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-mm-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )
     , decode(weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-mm-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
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
     , datediff(to_date(substr(a.inure_time, 1, 10), 'yyyy-mm-dd'), to_date(substr(a.trans_time, 1, 10), 'yyyy-mm-dd'),
                'dd')                                                                 as order_lead_time
     , case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end                                                       payment_mode
     , a.delivery_mode                                                                as delivery_method
     , NULLIF(a.payment_time, '')                                                     as payment_date
     , nvl(to_char(to_date(a.trans_time, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm'), '190001') as trans_month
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
                              / (1 + nvl(c.gst_rate, -1)) -- BME-2504 force division by 0 if gst_rate is not configured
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
                              / (1 + nvl(c.gst_rate, -1)) -- BME-2504 force division by 0 if gst_rate is not configured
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
     --20200921 根据Juewei需求修改，Fixed 场景offer commission有专门的计算逻辑，其它场景plu commission等于offer commission
     , case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
               then (d.sum_commission_fee_amount - d.sum_commission_tax_amount)
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end                                                                               as offer_commission_amount_excl_gst
     , case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
               then d.sum_commission_tax_amount
           else a.sum_commission_tax_amount
    end                                                                               as offer_commission_gst_amount
     , case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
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
     , concat(cast(trunc(c.gst_rate * 100) as int), '%')
     , a.ds
from (select *
      from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp6
      where order_no not in ('BME220318000005', 'BME220318000008')) a
         left join
     (select order_no
           , plu_code
           , sum(nvl(quantity, 0)) as quantity
      from rws_pams_report_prd.dws_gly_bme_report_ticket_expired
      where to_date(ticket_expired_date, 'yyyymmdd') < getdate()
        and ds = '20200624'
      group by order_no
             , plu_code) b
     on a.rwsreferenceno = b.order_no
         and a.plucode = b.plu_code
         left join
     (select order_No, max(gst_rate) / 100 gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_order_gst_rate_tmp
      group by order_No, ds) c
     on case
            when a.ds <> '100031'
                then '100031'
            else '100031'
            end = c.ds
         and a.order_No = c.order_no
         left join
     rws_pams_report_prd.dws_Attractions_Sales_sum_tmp4 d
     on a.order_no = d.order_no
         and a.offer_no = d.offer_no
         and nvl(a.fee_id, 0) = nvl(d.fee_id, 0)
         and d.ds = '100031'
         left join
     rws_pams_report_prd.dws_Attractions_Sales_sum_tmp6 e
     on a.order_no = e.order_no
         and a.plucode = e.plucode
         and a.ticket_price = e.ticket_price
         and nvl(a.fee_id, 0) = nvl(e.fee_id, 0)
         and e.ds = '100031'
         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f1
                   on a.order_No = f1.order_No

where a.ds = '100031'
union all
--添加 boca fee的记录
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
        trunc((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-mm-dd'),
                        to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd'))) / 7)
            +
        case
            when weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )                                                                              as order_week
     , decode(weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-mm-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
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
                               / (1 + nvl(c.gst_rate, -1)) -- BME-2504 force division by 0 if gst_rate is not configured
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
                               / (1 + nvl(c.gst_rate, -1)) -- BME-2504 force division by 0 if gst_rate is not configured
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
     , nvl(to_char(to_date(a.trans_time, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm'), '190001') as trans_month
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
                           / (1 + nvl(c.gst_rate, -1)) -- BME-2504 force division by 0 if gst_rate is not configured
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
                               / (1 + nvl(c.gst_rate, -1)) -- BME-2504 force division by 0 if gst_rate is not configured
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
                           / (1 + nvl(c.gst_rate, -1)) -- BME-2504 force division by 0 if gst_rate is not configured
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
     , concat(cast(trunc(c.gst_rate * 100) as int), '%')                                 gst_rate
     , a.ds
from rws_pams_report_prd.dws_boca_fee_tmp a
         left join
     (select order_No, max(gst_rate) / 100 gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_order_gst_rate_tmp
      group by order_No, ds) c
     on case
            when a.ds <> '100031'
                then '100031'
            else '100031'
            end = c.ds
         and a.order_No = c.order_no
         left join
     (select distinct order_No, trans_time
      from rws_pams_report_prd.dtp_pams_trans_trans_order
      where ds = '100031') f1
     on a.order_NO = f1.order_No
where a.coba_plu is not null
  and a.delivery_unit_amount is not null
  and a.delivery_count is not null
  and a.delivery_total_amount is not null
  and a.trans_type <> 'refund'
  and a.ds = '100031'
group by f1.trans_time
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
       , to_char(to_date(a.trans_time, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')
       , a.main_ta_id
       , a.ta_name
       , a.trans_order_customer_ta_id
       , concat(cast(trunc(c.gst_rate * 100) as int), '%')
       , a.ds;
--report 4-1 end

--report4, 4-2
insert
overwrite table rws_pams_report_prd.dws_Attractions_Sales_Report_ta_tmp2 partition (ds)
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
        trunc((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-mm-dd'),
                        to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd'))) / 7)
            +
        case
            when weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )                                                                              as order_week
     , decode(weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-mm-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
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
        trunc((datediff(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-mm-dd'),
                        to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-mm-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-mm-dd'))) / 7)
            +
        case
            when weekday(to_date(substr(a.ValidFrom, 1, 4) || '-01-01', 'yyyy-mm-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )                                                                              as validity_start_week
     , decode(weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-mm-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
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
     , nvl(to_char(to_date(a.trans_time, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm'), '190001') as trans_month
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
                       / (1 + nvl(e.gst_rate, -1)) -- BME-2504 force division by 0 if gst_rate is not configured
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
                       / (1 + nvl(e.gst_rate, -1)) -- BME-2504 force division by 0 if gst_rate is not configured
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
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
               then (b.sum_commission_fee_amount - b.sum_commission_tax_amount)
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end                                                                               as offer_commission_amount_excl_gst
     , case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
               then b.sum_commission_tax_amount
           else a.sum_commission_tax_amount
    end                                                                               as offer_comision_gst
     , case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
               then b.sum_commission_fee_amount
           else a.sum_commission_fee_amount
    end                                                                               as offer_commission_amount_inc_gst
     , a.card_type                                                                    as settlement_type
     , a.payment_reference_id
     , a.RwsReferenceNo                                                               as invoice_no
     , a.create_by
     , a.create_by_role_name_list                                                     as user_role_for_created
     , a.approve_by                                                                   as process_by
     , a.approve_by_role_name_list                                                    as user_role_for_process
     , a.ta_reference_no
     , a.ParkName                                                                     as theme_park_name
     , a.company_name                                                                 as customer_name
     , a.ta_id                                                                        as pams_customer_id
     , concat(cast(trunc(e.gst_rate * 100) as int), '%')                                 gst_rate
     , a.product_No
     , a.ds
from (select *
      from rws_pams_report_prd.dws_Attractions_Sales_Report_TA_tmp
      where order_no not in ('BME220318000005', 'BME220318000008')) a
         left join
     rws_pams_report_prd.dws_Attractions_Sales_sum_tmp4 b
     on a.order_no = b.order_no
         and a.offer_no = b.offer_no
         and nvl(a.fee_id, 0) = nvl(b.fee_id, 0)
         and b.ds = '100031'
         left join
     rws_pams_report_prd.dws_Attractions_Sales_sum_tmp5 c
     on a.order_no = c.order_no
         and nvl(a.fee_id, 0) = nvl(c.fee_id, 0)
         and c.ds = '100031'
         left join
     rws_pams_report_prd.dws_Attractions_Sales_sum_tmp8 d
     on a.order_no = d.order_no
         and a.offer_no = d.offer_no
         and nvl(a.agegroup, 0) = nvl(d.agegroup, 0)
         and nvl(a.park, 0) = nvl(d.park, 0)
         and nvl(a.fee_id, 0) = nvl(d.fee_id, 0)
         and d.ds = '100031'
         left join
     (select order_No, max(gst_rate) / 100 gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_order_gst_rate_tmp
      group by order_No, ds) e
     on case
            when a.ds <> '100031'
                then '100031'
            else '100031'
            end = e.ds
         and a.order_No = e.order_no
         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f1
                   on a.order_No = f1.order_No

where a.ds = '100031'
union all
--添加 boca fee的记录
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
        trunc((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-mm-dd'),
                        to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd'),
                        'dd')
            + 1
            + weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd'))) / 7)
            +
        case
            when weekday(to_date(substr(a.trans_time, 1, 4) || '-01-01', 'yyyy-mm-dd')) = 6
                then 0
            else 1
            end
    as bigint
       )                                                                              as order_week
     , decode(weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-mm-dd')), 0, 'MON', 1, 'TUE', 2, 'WED', 3, 'THU', 4,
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
     , nvl(to_char(to_date(a.trans_time, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm'), '190001') as trans_month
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
                               / (1 + nvl(c.gst_rate, -1)) -- BME-2504 force division by 0 if gst_rate is not configured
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
                           / (1 + nvl(c.gst_rate, -1)) -- BME-2504 force division by 0 if gst_rate is not configured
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
     , concat(cast(trunc(c.gst_rate * 100) as int), '%')                                 gst_rate
     , null                                                                              product_no
     , a.ds
from rws_pams_report_prd.dws_boca_fee_tmp a
         left join
     (select order_No, max(gst_rate) / 100 gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_order_gst_rate_tmp
      group by order_No, ds) c
     on case
            when a.ds <> '100031'
                then '100031'
            else '100031'
            end = c.ds
         and a.order_No = c.order_No
         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f1
                   on a.order_No = f1.order_No
where a.coba_plu is not null
  and a.delivery_unit_amount is not null
  and a.delivery_count is not null
  and a.delivery_total_amount is not null
  and a.trans_type <> 'refund'
  and a.ds = '100031'
group by f1.trans_time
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
       , to_char(to_date(a.trans_time, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')
       , a.main_ta_id
       , a.ta_name
       , a.card_type
       , a.payment_reference_id
       , a.trans_order_customer_ta_id
       , a.company_name
       , a.ta_id
       , a.delivery_unit_amount
       , concat(cast(trunc(c.gst_rate * 100) as int), '%')
       , a.ds;

insert
overwrite table rws_pams_report_prd.dws_Attractions_Sales_Report_TA partition (ds)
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
       ds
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
             replace(wm_concat('|', age_group), '|', '')   age_group,
             wm_concat(',', theme_park)                    theme_park,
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
             sum(nvl(offer_commission_amount_excl_gst, 0)) offer_commission_amount_excl_gst,
             sum(nvl(offer_commission_gst_amount, 0))      offer_commission_gst_amount,
             sum(nvl(offer_commission_amount_inc_gst, 0))  offer_commission_amount_inc_gst,
             settlement_type,
             payment_reference_id,
             invoice_no,
             created_by,
             user_role_for_created,
             process_by,
             user_role_for_process,
             ta_reference_no,
             wm_concat(',', theme_park_name)               theme_park_name,
             customer_name,
             pams_customer_id,
             gst_rate,
             product_No,
             ds
      from rws_pams_report_prd.dws_Attractions_Sales_Report_ta_tmp2
      where ds = 100031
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
               -- theme_park,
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
               --theme_park_name,
               customer_name,
               pams_customer_id,
               gst_rate,
               product_No,
               ds) a1;
