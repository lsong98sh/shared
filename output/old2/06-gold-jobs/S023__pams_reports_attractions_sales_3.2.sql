-- ---------------------------------------------------------------------------
-- key      : S023
-- job      : pams_reports_attractions_sales_3.2
-- layer    : gold
-- variant  : legacy
-- target(s): parms.gold_report_bmereport_report_attractions_sales, parms.silver_job_sit_dws_attractions_sales_report_ta_tmp2, parms.gold_report_bmereport_report_attractions_sales_ta
-- baseline : toolkit/_baseline/prd_dataworks/pams_reports_attractions_sales_3.2.sql
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'pipes': 20, 'decode': 14, 'decode_left': 0, 'wm_concat': 3, 'decimal': 0, 'hints': 0, 'nvl': 52, 'datefunc': 81, 'trunc': 12, 'star': 2}
-- ---------------------------------------------------------------------------
-- 列名对齐 : gold_report_bmereport_report_attractions_sales: 82->83 补 id; silver_job_sit_dws_attractions_sales_report_ta_tmp2: 56->57 末尾补 1 列; gold_report_bmereport_report_attractions_sales_ta: 55->56 补 id
CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_attractions_sales USING DELTA AS
select
  NULL AS `id`,
  NULLIF(f1.trans_time, '') AS `source`,
  case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end AS `country_of_residence`,
  a.country AS `pams_booking_id`,
  a.order_no AS `galaxy_order_id`,
  case
           when trans_type in ('revalidation', 'return revalidation') and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end AS `order_status`,
  case
           when a.trans_status = 'Complete'
               then 'Confirmed'
           when a.trans_status = 'Confirmed' and a.trans_type = 'refund'
               then 'Pending Refund'
           when a.trans_status = 'Confirmed' and a.trans_type in ('revalidation', 'return revalidation')
               then 'Pending order No.'
           else a.trans_status
    end AS `order_date`,
  NULLIF(substr(a.trans_time, 1, 10), '') AS `order_year`,
  substr(a.trans_time, 1, 4) AS `order_month`,
  CASE WHEN substr(a.trans_time, 6, 2) = '01' THEN 'JAN' WHEN substr(a.trans_time, 6, 2) = '02' THEN 'FEB' WHEN substr(a.trans_time, 6, 2) = '03' THEN 'MAR' WHEN substr(a.trans_time, 6, 2) = '04' THEN 'APR' WHEN substr(a.trans_time, 6, 2) = '05' THEN 'MAY' WHEN substr(a.trans_time, 6, 2) = '06' THEN 'JUN' WHEN substr(a.trans_time, 6, 2) = '07' THEN 'JUL' WHEN substr(a.trans_time, 6, 2) = '08' THEN 'AUG' WHEN substr(a.trans_time, 6, 2) = '09' THEN 'SEP' WHEN substr(a.trans_time, 6, 2) = '10' THEN 'OCT' WHEN substr(a.trans_time, 6, 2) = '11' THEN 'NOV' WHEN substr(a.trans_time, 6, 2) = '12' THEN 'DEC' ELSE NULL END AS `order_week`,
  cast(
        cast((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd'),
                        to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       ) AS `order_day`,
  CASE WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 0 THEN 'MON' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 1 THEN 'TUE' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 2 THEN 'WED' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 3 THEN 'THU' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 4 THEN 'FRI' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 5 THEN 'SAT' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 6 THEN 'SUN' ELSE NULL END AS `validity_start_date`,
  NULLIF(a.ValidFrom, '') AS `validity_start_year`,
  substr(a.ValidFrom, 1, 4) AS `validity_start_quarter`,
  CASE WHEN substr(a.ValidFrom, 6, 2) = '01' THEN 'Q1' WHEN substr(a.ValidFrom, 6, 2) = '02' THEN 'Q1' WHEN substr(a.ValidFrom, 6, 2) = '03' THEN 'Q1' WHEN substr(a.ValidFrom, 6, 2) = '04' THEN 'Q2' WHEN substr(a.ValidFrom, 6, 2) = '05' THEN 'Q2' WHEN substr(a.ValidFrom, 6, 2) = '06' THEN 'Q2' WHEN substr(a.ValidFrom, 6, 2) = '07' THEN 'Q3' WHEN substr(a.ValidFrom, 6, 2) = '08' THEN 'Q3' WHEN substr(a.ValidFrom, 6, 2) = '09' THEN 'Q3' WHEN substr(a.ValidFrom, 6, 2) = '10' THEN 'Q4' WHEN substr(a.ValidFrom, 6, 2) = '11' THEN 'Q4' WHEN substr(a.ValidFrom, 6, 2) = '12' THEN 'Q4' ELSE NULL END AS `validity_start_month`,
  CASE WHEN substr(a.ValidFrom, 6, 2) = '01' THEN 'JAN' WHEN substr(a.ValidFrom, 6, 2) = '02' THEN 'FEB' WHEN substr(a.ValidFrom, 6, 2) = '03' THEN 'MAR' WHEN substr(a.ValidFrom, 6, 2) = '04' THEN 'APR' WHEN substr(a.ValidFrom, 6, 2) = '05' THEN 'MAY' WHEN substr(a.ValidFrom, 6, 2) = '06' THEN 'JUN' WHEN substr(a.ValidFrom, 6, 2) = '07' THEN 'JUL' WHEN substr(a.ValidFrom, 6, 2) = '08' THEN 'AUG' WHEN substr(a.ValidFrom, 6, 2) = '09' THEN 'SEP' WHEN substr(a.ValidFrom, 6, 2) = '10' THEN 'OCT' WHEN substr(a.ValidFrom, 6, 2) = '11' THEN 'NOV' WHEN substr(a.ValidFrom, 6, 2) = '12' THEN 'DEC' ELSE NULL END AS `validity_start_week`,
  cast(
        cast((datediff(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd'),
                        to_date(concat(substr(a.ValidFrom, 1, 4), '-01-01'), 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(concat(substr(a.ValidFrom, 1, 4), '-01-01'), 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(concat(substr(a.ValidFrom, 1, 4), '-01-01'), 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       ) AS `validity_start_day`,
  CASE WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 0 THEN 'MON' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 1 THEN 'TUE' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 2 THEN 'WED' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 3 THEN 'THU' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 4 THEN 'FRI' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 5 THEN 'SAT' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 6 THEN 'SUN' ELSE NULL END AS `show_time`,
  NULLIF(a.sessiontime, '') AS `pams_customer_id`,
  a.ta_id AS `galaxy_customer_id`,
  a.galaxy_customer_id AS `customer_name`,
  a.company_name AS `category_type`,
  a.category AS `category_name`,
  a.DICT_NAME_category_name AS `customer_group`,
  a.customer_group AS `customer_group_name`,
  a.dict_name_customer_group_name AS `account_manager`,
  a.sales_person AS `ta_market`,
  a.market AS `ta_market_name`,
  a.DICT_NAME_ta_market_name AS `plu`,
  a.plucode AS `plu_description`,
  a.pludescription AS `offer_code`,
  a.offer_identifier AS `item_description`,
  a.offer_description AS `age_group`,
  a.agegroup AS `quantity_ordered`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * case
          when a.sum_NumOfPaxReal > 0
              then a.calcu_offer_qty
          else a.sum_product_qty
           end AS `quantity_issued`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * case
          when a.sum_NumOfPaxReal > 0
              then a.calcu_offer_qty
          else a.sum_product_qty
           end AS `quantity_used`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * case
          when coalesce(a.sum_NumOfPaxReal, 0) > 0 and a.sum_quantity_used > 0
              then a.calcu_offer_qty
          when coalesce(a.sum_NumOfPaxReal, 0) > 0 and a.sum_quantity_used = 0
              then 0
          else a.sum_quantity_used
           end AS `ticket_balance`,
  case
           when a.trans_type = 'refund'
               then 0
           else 1
           end
    *
       case
           when coalesce(a.sum_NumOfPaxReal, 0) > 0 and a.sum_quantity_used > 0
               then 0
           when coalesce(a.sum_NumOfPaxReal, 0) > 0 and a.sum_quantity_used = 0
               then a.calcu_offer_qty
           else (case
                     when a.sum_NumOfPaxReal > 0
                         then a.calcu_offer_qty
                     else a.sum_product_qty
                     end
               - a.sum_quantity_used
               )
           end AS `no_of_tickets_expired`,
  b.quantity AS `unit_price`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.product_basic_price AS `total_amount_inc_gst`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.sum_fee_net_amount AS `total_amount_exc_gst`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    *
       (a.sum_fee_net_amount - a.sum_tax_amount) AS `fixed_commission_amount_excl_gst`,
  case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end AS `fixed_commission_gst`,
  case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           else a.sum_commission_tax_amount
    end AS `fixed_commission_inc_gst`,
  case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           else a.sum_commission_fee_amount
    end AS `net_sales_revenue`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * (
           a.sum_fee_net_amount - a.sum_tax_amount
               - abs(a.sum_commission_fee_amount)
           ) AS `commission_model`,
  a.commission_model AS `theme_park`,
  a.park AS `day_admission`,
  case
           when a.TicketType in ('Single Express', 'Unlimited Express', 'Voucher', 'Others')
               then 'MISC Products'
           else a.Day_Admission
    end AS `ticket_type`,
  case
           when a.Package_Flag = 'Y'
               then a.pkg_TicketType
           else a.TicketType
    end AS `order_lead_time`,
  datediff(to_date(substr(a.inure_time, 1, 10), 'yyyy-MM-dd'), to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd'),
                'dd') AS `payment_mode`,
  case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end AS `delivery_method`,
  a.delivery_mode AS `payment_date`,
  NULLIF(a.payment_time, '') AS `trans_month`,
  coalesce(date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM'), '190001') AS `main_ta_id`,
  a.main_ta_id AS `create_time`,
  getdate() AS `update_time`,
  getdate() AS `order_type`,
  concat(upper(substr(a.trans_type, 1, 1)), substr(a.trans_type, 2)) AS `sub_customer_name`,
  coalesce(a.ta_name, '-') AS `sub_customer_id`,
  coalesce(a.trans_order_customer_ta_id, '-') AS `offer_name`,
  a.offer_name AS `offer_quantity_ordered`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_qty AS `offer_quantity_issued`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_qty AS `offer_unit_price`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_unit_price AS `total_amount_gst`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.sum_tax_amount AS `total_offer_amount_excl_gst`,
  case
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
                          coalesce(c.gst_rate, -1)
                              / (1 + coalesce(c.gst_rate, -1)) 
                              * a.calcu_offer_qty * a.calcu_offer_unit_price
                      , 2
                  )
                  )
           end AS `total_offer_gst_amount`,
  case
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
                          coalesce(c.gst_rate, -1)
                              / (1 + coalesce(c.gst_rate, -1)) 
                              * a.calcu_offer_qty * a.calcu_offer_unit_price
                      , 2
                  )
                  )
           end AS `total_offer_amount_incl_gst`,
  case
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
           end AS `offer_commission_amount_excl_gst`,
  case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then (d.sum_commission_fee_amount - d.sum_commission_tax_amount)
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end AS `offer_commission_gst_amount`,
  case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then d.sum_commission_tax_amount
           else a.sum_commission_tax_amount
    end AS `offer_commission_amount_inc_gst`,
  case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then d.sum_commission_fee_amount
           else a.sum_commission_fee_amount
    end AS `payment_amount_by_plu`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * e.sum_fee_net_amount_exclude_voucher AS `settlement_type`,
  a.card_type AS `payment_reference_id`,
  a.payment_reference_id AS `invoice_no`,
  a.RwsReferenceNo AS `created_by`,
  a.create_by AS `user_role_for_created`,
  a.create_by_role_name_list AS `process_by`,
  a.approve_by AS `user_role_for_process`,
  a.approve_by_role_name_list AS `ta_reference_no`,
  a.ta_reference_no AS `theme_park_name`,
  a.ParkName AS `trans_time`,
  concat(cast(cast(c.gst_rate * 100 as bigint) as int), '%') AS `gst_rate`
from (select `order_no`, `offer_no`, `product_basic_price`, `fee_id`, `inure_time`, `trans_type`, `trans_channel`, `trans_status`, `comments`, `trans_time`, `payment_mode`, `payment_time`, `create_by`, `approve_by`, `trans_order_customer_ta_id`, `ta_name`, `main_ta_id`, `main_ta_name`, `country`, `offer_name`, `calcu_offer_qty`, `calcu_offer_unit_price`, `sum_product_qty`, `ticket_price`, `peoplesoft_ar_account_id`, `agent_ta_mapping_ta_id`, `ta_id`, `market`, `sales_person`, `company_name`, `customer_group`, `category`, `commission_model`, `galaxy_customer_id`, `gst_indicator`, `plucode`, `rwsreferenceno`, `pludescription`, `package_flag`, `sum_plu_benefit_voucher_amount`, `sum_plu_benefit_voucher_tax`, `park`, `parkname`, `sessiontime`, `validfrom`, `agegroup`, `day_admission`, `tickettype`, `pkg_tickettype`, `offer_identifier`, `offer_description`, `dict_name_category_name`, `dict_name_customer_group_name`, `dict_name_ta_market_name`, `order_source_channel`, `attractiongrouptype`, `voucheronly`, `bundlename`, `ta_reference_no`, `content_value`, `delivery_mode`, `create_by_role_name_list`, `approve_by_role_name_list`, `payment_reference_id`, `invoice_no`, `commission_type`, `commission_status_time`, `card_type`, `offer_price`, `offer_fee_net_amount`, `offer_tax_amount`, `offer_commission_fee_amount`, `offer_commission_tax_amount`, `sum_fee_net_amount`, `sum_tax_amount`, `sum_commission_fee_amount`, `sum_commission_tax_amount`, `ticket_quantity`, `sum_numofpaxreal`, `sum_quantity_used`, `product_no` from parms.silver_job_sit_dws_attractions_sales_report_rws_tmp6
      where order_no not in ('BME220318000005', 'BME220318000008')) a
         left join
     (select order_no
           , plu_code
           , sum(coalesce(quantity, 0)) as quantity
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
         and coalesce(a.fee_id, 0) = coalesce(d.fee_id, 0) left join
     parms.silver_job_sit_dws_attractions_sales_sum_tmp6 e
     on a.order_no = e.order_no
         and a.plucode = e.plucode
         and a.ticket_price = e.ticket_price
         and coalesce(a.fee_id, 0) = coalesce(e.fee_id, 0) left join (select distinct order_No, trans_time
                    from parms.silver_job_sit_correct_trans_order
                    ) f1
                   on a.order_No = f1.order_No

union all

select
  NULL AS `id`,
  NULLIF(f1.trans_time, '') AS `source`,
  case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end AS `country_of_residence`,
  a.country AS `pams_booking_id`,
  a.order_no AS `galaxy_order_id`,
  case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end AS `order_status`,
  case
           when a.trans_status = 'Complete'
               then 'Confirmed'
           when a.trans_status = 'Confirmed' and a.trans_type = 'refund'
               then 'Pending Refund'
           when a.trans_status = 'Confirmed' and a.trans_type = 'revalidation'
               then 'Pending order No.'
           else a.trans_status
    end AS `order_date`,
  NULLIF(substr(a.trans_time, 1, 10), '') AS `order_year`,
  substr(a.trans_time, 1, 4) AS `order_month`,
  CASE WHEN substr(a.trans_time, 6, 2) = '01' THEN 'JAN' WHEN substr(a.trans_time, 6, 2) = '02' THEN 'FEB' WHEN substr(a.trans_time, 6, 2) = '03' THEN 'MAR' WHEN substr(a.trans_time, 6, 2) = '04' THEN 'APR' WHEN substr(a.trans_time, 6, 2) = '05' THEN 'MAY' WHEN substr(a.trans_time, 6, 2) = '06' THEN 'JUN' WHEN substr(a.trans_time, 6, 2) = '07' THEN 'JUL' WHEN substr(a.trans_time, 6, 2) = '08' THEN 'AUG' WHEN substr(a.trans_time, 6, 2) = '09' THEN 'SEP' WHEN substr(a.trans_time, 6, 2) = '10' THEN 'OCT' WHEN substr(a.trans_time, 6, 2) = '11' THEN 'NOV' WHEN substr(a.trans_time, 6, 2) = '12' THEN 'DEC' ELSE NULL END AS `order_week`,
  cast(
        cast((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd'),
                        to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       ) AS `order_day`,
  CASE WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 0 THEN 'MON' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 1 THEN 'TUE' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 2 THEN 'WED' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 3 THEN 'THU' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 4 THEN 'FRI' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 5 THEN 'SAT' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 6 THEN 'SUN' ELSE NULL END AS `validity_start_date`,
  NULLIF('', '') AS `validity_start_year`,
  null AS `validity_start_quarter`,
  '' AS `validity_start_month`,
  '' AS `validity_start_week`,
  null AS `validity_start_day`,
  '' AS `show_time`,
  NULLIF('', '') AS `pams_customer_id`,
  a.ta_id AS `galaxy_customer_id`,
  a.galaxy_customer_id AS `customer_name`,
  a.company_name AS `category_type`,
  a.category AS `category_name`,
  a.DICT_NAME_category_name AS `customer_group`,
  a.customer_group AS `customer_group_name`,
  a.dict_name_customer_group_name AS `account_manager`,
  a.sales_person AS `ta_market`,
  a.market AS `ta_market_name`,
  a.DICT_NAME_ta_market_name AS `plu`,
  a.coba_plu AS `plu_description`,
  a.plu_desc AS `offer_code`,
  '' AS `item_description`,
  '' AS `age_group`,
  '' AS `quantity_ordered`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count) AS `quantity_issued`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count) AS `quantity_used`,
  null AS `ticket_balance`,
  null AS `no_of_tickets_expired`,
  null AS `unit_price`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.delivery_unit_amount AS `total_amount_inc_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_total_amount) AS `total_amount_exc_gst`,
  case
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
                           coalesce(c.gst_rate, -1)
                               / (1 + coalesce(c.gst_rate, -1)) 
                               * a.delivery_unit_amount
                       , 2
                   )
                       * a.delivery_count
           )
           ) AS `fixed_commission_amount_excl_gst`,
  0 AS `fixed_commission_gst`,
  0 AS `fixed_commission_inc_gst`,
  0 AS `net_sales_revenue`,
  case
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
                           coalesce(c.gst_rate, -1)
                               / (1 + coalesce(c.gst_rate, -1)) 
                               * a.delivery_unit_amount
                       , 2
                   )
                       * a.delivery_count
           )
           ) AS `commission_model`,
  a.commissionable_TA AS `theme_park`,
  '' AS `day_admission`,
  'MISC Products' AS `ticket_type`,
  'Others' AS `order_lead_time`,
  null AS `payment_mode`,
  case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end AS `delivery_method`,
  a.delivery_mode AS `payment_date`,
  NULLIF(a.payment_time, '') AS `trans_month`,
  coalesce(date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM'), '190001') AS `main_ta_id`,
  a.main_ta_id AS `create_time`,
  getdate() AS `update_time`,
  getdate() AS `order_type`,
  concat(upper(substr(a.trans_type, 1, 1)), substr(a.trans_type, 2)) AS `sub_customer_name`,
  coalesce(a.ta_name, '-') AS `sub_customer_id`,
  coalesce(a.trans_order_customer_ta_id, '-') AS `offer_name`,
  'BOCA' AS `offer_quantity_ordered`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count) AS `offer_quantity_issued`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count) AS `offer_unit_price`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.delivery_unit_amount AS `total_amount_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(
               round
               (
                       coalesce(c.gst_rate, -1)
                           / (1 + coalesce(c.gst_rate, -1)) 
                           * a.delivery_unit_amount
                   , 2
               )
                   * a.delivery_count
      ) AS `total_offer_amount_excl_gst`,
  case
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
                           coalesce(c.gst_rate, -1)
                               / (1 + coalesce(c.gst_rate, -1)) 
                               * a.delivery_unit_amount
                       , 2
                   )
                       * a.delivery_count
           )
           ) AS `total_offer_gst_amount`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       sum(
               round
               (
                       coalesce(c.gst_rate, -1)
                           / (1 + coalesce(c.gst_rate, -1)) 
                           * a.delivery_unit_amount
                   , 2
               )
                   * a.delivery_count
       ) AS `total_offer_amount_incl_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_total_amount) AS `offer_commission_amount_excl_gst`,
  0 AS `offer_commission_gst_amount`,
  0 AS `offer_commission_amount_inc_gst`,
  0 AS `payment_amount_by_plu`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_total_amount) AS `settlement_type`,
  a.card_type AS `payment_reference_id`,
  a.payment_reference_id AS `invoice_no`,
  a.RwsReferenceNo AS `created_by`,
  '' AS `user_role_for_created`,
  '' AS `process_by`,
  '' AS `user_role_for_process`,
  '' AS `ta_reference_no`,
  '' AS `theme_park_name`,
  '' AS `trans_time`,
  concat(cast(cast(c.gst_rate * 100 as bigint) as int), '%') AS `gst_rate`
from parms.silver_job_sit_dws_boca_fee_tmp a
         left join
     (select order_No, max(gst_rate) / 100 gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) c
     ON a.order_No = c.order_no
         left join
     (select distinct order_No, trans_time
      from parms.silver_job_sit_correct_trans_order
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
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_report_ta_tmp2 USING DELTA AS
select
  f1.trans_time AS `order_date_special_define`,
  case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end AS `source`,
  a.country AS `country_of_residence`,
  a.order_no AS `pams_booking_id`,
  case
           when trans_type in ('revalidation', 'return revalidation') and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end AS `galaxy_order_id`,
  case
           when a.trans_status = 'Complete'
               then 'Confirmed'
           when a.trans_status = 'Confirmed' and a.trans_type = 'refund'
               then 'Pending Refund'
           when a.trans_status = 'Confirmed' and a.trans_type in ('revalidation', 'return revalidation')
               then 'Pending order No.'
           else a.trans_status
    end AS `order_status`,
  substr(a.trans_time, 1, 10) AS `order_date`,
  substr(a.trans_time, 1, 4) AS `order_year`,
  CASE WHEN substr(a.trans_time, 6, 2) = '01' THEN 'JAN' WHEN substr(a.trans_time, 6, 2) = '02' THEN 'FEB' WHEN substr(a.trans_time, 6, 2) = '03' THEN 'MAR' WHEN substr(a.trans_time, 6, 2) = '04' THEN 'APR' WHEN substr(a.trans_time, 6, 2) = '05' THEN 'MAY' WHEN substr(a.trans_time, 6, 2) = '06' THEN 'JUN' WHEN substr(a.trans_time, 6, 2) = '07' THEN 'JUL' WHEN substr(a.trans_time, 6, 2) = '08' THEN 'AUG' WHEN substr(a.trans_time, 6, 2) = '09' THEN 'SEP' WHEN substr(a.trans_time, 6, 2) = '10' THEN 'OCT' WHEN substr(a.trans_time, 6, 2) = '11' THEN 'NOV' WHEN substr(a.trans_time, 6, 2) = '12' THEN 'DEC' ELSE NULL END AS `order_month`,
  cast(
        cast((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd'),
                        to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       ) AS `order_week`,
  CASE WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 0 THEN 'MON' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 1 THEN 'TUE' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 2 THEN 'WED' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 3 THEN 'THU' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 4 THEN 'FRI' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 5 THEN 'SAT' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 6 THEN 'SUN' ELSE NULL END AS `order_day`,
  a.ValidFrom AS `validity_start_date`,
  substr(a.ValidFrom, 1, 4) AS `validity_start_year`,
  CASE WHEN substr(a.ValidFrom, 6, 2) = '01' THEN 'Q1' WHEN substr(a.ValidFrom, 6, 2) = '02' THEN 'Q1' WHEN substr(a.ValidFrom, 6, 2) = '03' THEN 'Q1' WHEN substr(a.ValidFrom, 6, 2) = '04' THEN 'Q2' WHEN substr(a.ValidFrom, 6, 2) = '05' THEN 'Q2' WHEN substr(a.ValidFrom, 6, 2) = '06' THEN 'Q2' WHEN substr(a.ValidFrom, 6, 2) = '07' THEN 'Q3' WHEN substr(a.ValidFrom, 6, 2) = '08' THEN 'Q3' WHEN substr(a.ValidFrom, 6, 2) = '09' THEN 'Q3' WHEN substr(a.ValidFrom, 6, 2) = '10' THEN 'Q4' WHEN substr(a.ValidFrom, 6, 2) = '11' THEN 'Q4' WHEN substr(a.ValidFrom, 6, 2) = '12' THEN 'Q4' ELSE NULL END AS `validity_start_quarter`,
  CASE WHEN substr(a.ValidFrom, 6, 2) = '01' THEN 'JAN' WHEN substr(a.ValidFrom, 6, 2) = '02' THEN 'FEB' WHEN substr(a.ValidFrom, 6, 2) = '03' THEN 'MAR' WHEN substr(a.ValidFrom, 6, 2) = '04' THEN 'APR' WHEN substr(a.ValidFrom, 6, 2) = '05' THEN 'MAY' WHEN substr(a.ValidFrom, 6, 2) = '06' THEN 'JUN' WHEN substr(a.ValidFrom, 6, 2) = '07' THEN 'JUL' WHEN substr(a.ValidFrom, 6, 2) = '08' THEN 'AUG' WHEN substr(a.ValidFrom, 6, 2) = '09' THEN 'SEP' WHEN substr(a.ValidFrom, 6, 2) = '10' THEN 'OCT' WHEN substr(a.ValidFrom, 6, 2) = '11' THEN 'NOV' WHEN substr(a.ValidFrom, 6, 2) = '12' THEN 'DEC' ELSE NULL END AS `validity_start_month`,
  cast(
        cast((datediff(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd'),
                        to_date(concat(substr(a.ValidFrom, 1, 4), '-01-01'), 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(concat(substr(a.ValidFrom, 1, 4), '-01-01'), 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(concat(substr(a.ValidFrom, 1, 4), '-01-01'), 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       ) AS `validity_start_week`,
  CASE WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 0 THEN 'MON' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 1 THEN 'TUE' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 2 THEN 'WED' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 3 THEN 'THU' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 4 THEN 'FRI' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 5 THEN 'SAT' WHEN weekday(to_date(substr(a.ValidFrom, 1, 10), 'yyyy-MM-dd')) = 6 THEN 'SUN' ELSE NULL END AS `validity_start_day`,
  a.sessiontime AS `show_time`,
  a.offer_identifier AS `offer_code`,
  a.agegroup AS `age_group`,
  a.park AS `theme_park`,
  '' AS `day_admission`,
  '' AS `ticket_type`,
  case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end AS `payment_mode`,
  a.delivery_mode AS `delivery_method`,
  a.payment_time AS `payment_date`,
  coalesce(date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM'), '190001') AS `trans_month`,
  a.main_ta_id AS `main_ta_id`,
  getdate() AS `create_time`,
  getdate() AS `update_time`,
  a.trans_type AS `order_type`,
  a.ta_name AS `sub_customer_name`,
  a.trans_order_customer_ta_id AS `sub_customer_id`,
  a.offer_name AS `offer_name`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_qty AS `offer_quantity_ordered`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_qty AS `offer_quantity_issued`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    * a.calcu_offer_unit_price AS `offer_unit_price`,
  case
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
                   coalesce(e.gst_rate, -1)
                       / (1 + coalesce(e.gst_rate, -1)) 
                       * a.calcu_offer_qty * a.calcu_offer_unit_price
               , 2
           )
           ) AS `total_offer_amount_excl_gst`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    *
       (
           round
           (
                   coalesce(e.gst_rate, -1)
                       / (1 + coalesce(e.gst_rate, -1)) 
                       * a.calcu_offer_qty * a.calcu_offer_unit_price
               , 2
           )
           ) AS `total_offer_gst_amount`,
  case
           when a.trans_type in ('refund', 'return revalidation')
               then -1
           else 1
           end
    *
       (
           a.calcu_offer_qty * a.calcu_offer_unit_price
           ) AS `total_offer_amount_incl_gst`,
  case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then (b.sum_commission_fee_amount - b.sum_commission_tax_amount)
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end AS `offer_commission_amount_excl_gst`,
  case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then b.sum_commission_tax_amount
           else a.sum_commission_tax_amount
    end AS `offer_commission_gst_amount`,
  case
           when a.trans_type in ('revalidation', 'return revalidation')
               then 0
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' 
               then b.sum_commission_fee_amount
           else a.sum_commission_fee_amount
    end AS `offer_commission_amount_inc_gst`,
  a.card_type AS `settlement_type`,
  a.payment_reference_id AS `payment_reference_id`,
  a.RwsReferenceNo AS `invoice_no`,
  a.create_by AS `created_by`,
  a.create_by_role_name_list AS `user_role_for_created`,
  a.approve_by AS `process_by`,
  a.approve_by_role_name_list AS `user_role_for_process`,
  a.ta_reference_no AS `ta_reference_no`,
  a.ParkName AS `theme_park_name`,
  a.company_name AS `customer_name`,
  a.ta_id AS `pams_customer_id`,
  concat(cast(cast(e.gst_rate * 100 as bigint) as int), '%') AS `gst_rate`,
  a.product_No AS `product_no`,
  NULL AS `source_system`
from (select `order_no`, `offer_no`, `fee_id`, `trans_type`, `trans_channel`, `trans_status`, `comments`, `trans_time`, `payment_mode`, `payment_time`, `create_by`, `approve_by`, `ta_id`, `company_name`, `trans_order_customer_ta_id`, `ta_name`, `main_ta_id`, `country`, `offer_name`, `calcu_offer_qty`, `calcu_offer_unit_price`, `sum_numofpaxreal`, `sum_product_qty`, `gst_indicator`, `rwsreferenceno`, `package_flag`, `park`, `parkname`, `sessiontime`, `validfrom`, `agegroup`, `offer_identifier`, `ta_reference_no`, `delivery_mode`, `create_by_role_name_list`, `approve_by_role_name_list`, `payment_reference_id`, `order_source_channel`, `attractiongrouptype`, `voucheronly`, `bundlename`, `invoice_no`, `card_type`, `offer_fee_net_amount`, `offer_tax_amount`, `sum_commission_fee_amount`, `sum_commission_tax_amount`, `product_no` from parms.silver_job_sit_dws_attractions_sales_report_ta_tmp
      where order_no not in ('BME220318000005', 'BME220318000008')) a
         left join
     parms.silver_job_sit_dws_attractions_sales_sum_tmp4 b
     on a.order_no = b.order_no
         and a.offer_no = b.offer_no
         and coalesce(a.fee_id, 0) = coalesce(b.fee_id, 0) left join
     parms.silver_job_sit_dws_attractions_sales_sum_tmp5 c
     on a.order_no = c.order_no
         and coalesce(a.fee_id, 0) = coalesce(c.fee_id, 0) left join
     parms.silver_job_sit_dws_attractions_sales_sum_tmp8 d
     on a.order_no = d.order_no
         and a.offer_no = d.offer_no
         and coalesce(a.agegroup, 0) = coalesce(d.agegroup, 0)
         and coalesce(a.park, 0) = coalesce(d.park, 0)
         and coalesce(a.fee_id, 0) = coalesce(d.fee_id, 0) left join
     (select order_No, max(gst_rate) / 100 gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) e
     ON a.order_No = e.order_no
         left join (select distinct order_No, trans_time
                    from parms.silver_job_sit_correct_trans_order
                    ) f1
                   on a.order_No = f1.order_No

union all

select
  f1.trans_time AS `order_date_special_define`,
  case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end AS `source`,
  a.country AS `country_of_residence`,
  a.order_no AS `pams_booking_id`,
  case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end AS `galaxy_order_id`,
  case
           when a.trans_status = 'Complete'
               then 'Confirmed'
           when a.trans_status = 'Confirmed' and a.trans_type = 'refund'
               then 'Pending Refund'
           when a.trans_status = 'Confirmed' and a.trans_type = 'revalidation'
               then 'Pending order No.'
           else a.trans_status
    end AS `order_status`,
  substr(a.trans_time, 1, 10) AS `order_date`,
  substr(a.trans_time, 1, 4) AS `order_year`,
  CASE WHEN substr(a.trans_time, 6, 2) = '01' THEN 'JAN' WHEN substr(a.trans_time, 6, 2) = '02' THEN 'FEB' WHEN substr(a.trans_time, 6, 2) = '03' THEN 'MAR' WHEN substr(a.trans_time, 6, 2) = '04' THEN 'APR' WHEN substr(a.trans_time, 6, 2) = '05' THEN 'MAY' WHEN substr(a.trans_time, 6, 2) = '06' THEN 'JUN' WHEN substr(a.trans_time, 6, 2) = '07' THEN 'JUL' WHEN substr(a.trans_time, 6, 2) = '08' THEN 'AUG' WHEN substr(a.trans_time, 6, 2) = '09' THEN 'SEP' WHEN substr(a.trans_time, 6, 2) = '10' THEN 'OCT' WHEN substr(a.trans_time, 6, 2) = '11' THEN 'NOV' WHEN substr(a.trans_time, 6, 2) = '12' THEN 'DEC' ELSE NULL END AS `order_month`,
  cast(
        cast((datediff(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd'),
                        to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd'),
                        'dd')
            + 1
            + weekday(to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd'))) / 7 as bigint)
            +
        case
            when weekday(to_date(concat(substr(a.trans_time, 1, 4), '-01-01'), 'yyyy-MM-dd')) = 6
                then 0
            else 1
            end
    as bigint
       ) AS `order_week`,
  CASE WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 0 THEN 'MON' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 1 THEN 'TUE' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 2 THEN 'WED' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 3 THEN 'THU' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 4 THEN 'FRI' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 5 THEN 'SAT' WHEN weekday(to_date(substr(a.trans_time, 1, 10), 'yyyy-MM-dd')) = 6 THEN 'SUN' ELSE NULL END AS `order_day`,
  '' AS `validity_start_date`,
  null AS `validity_start_year`,
  '' AS `validity_start_quarter`,
  '' AS `validity_start_month`,
  null AS `validity_start_week`,
  '' AS `validity_start_day`,
  '' AS `show_time`,
  '' AS `offer_code`,
  '' AS `age_group`,
  '' AS `theme_park`,
  '' AS `day_admission`,
  '' AS `ticket_type`,
  case
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode end AS `payment_mode`,
  a.delivery_mode AS `delivery_method`,
  a.payment_time AS `payment_date`,
  coalesce(date_format(to_timestamp(a.trans_time, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM'), '190001') AS `trans_month`,
  a.main_ta_id AS `main_ta_id`,
  getdate() AS `create_time`,
  getdate() AS `update_time`,
  a.trans_type AS `order_type`,
  a.ta_name AS `sub_customer_name`,
  a.trans_order_customer_ta_id AS `sub_customer_id`,
  'BOCA' AS `offer_name`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count) AS `offer_quantity_ordered`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_count) AS `offer_quantity_issued`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.delivery_unit_amount AS `offer_unit_price`,
  case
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
                           coalesce(c.gst_rate, -1)
                               / (1 + coalesce(c.gst_rate, -1)) 
                               * a.delivery_unit_amount
                       , 2
                   )
                       * a.delivery_count
           )
           ) AS `total_offer_amount_excl_gst`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       sum(
               round
               (
                       coalesce(c.gst_rate, -1)
                           / (1 + coalesce(c.gst_rate, -1)) 
                           * a.delivery_unit_amount
                   , 2
               )
                   * a.delivery_count
       ) AS `total_offer_gst_amount`,
  case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * sum(a.delivery_total_amount) AS `total_offer_amount_incl_gst`,
  0 AS `offer_commission_amount_excl_gst`,
  0 AS `offer_commission_gst_amount`,
  0 AS `offer_commission_amount_inc_gst`,
  a.card_type AS `settlement_type`,
  a.payment_reference_id AS `payment_reference_id`,
  a.RwsReferenceNo AS `invoice_no`,
  '' AS `created_by`,
  '' AS `user_role_for_created`,
  '' AS `process_by`,
  '' AS `user_role_for_process`,
  '' AS `ta_reference_no`,
  '' AS `theme_park_name`,
  a.company_name AS `customer_name`,
  a.ta_id AS `pams_customer_id`,
  concat(cast(cast(c.gst_rate * 100 as bigint) as int), '%') AS `gst_rate`,
  null AS `product_no`,
  NULL AS `source_system`
from parms.silver_job_sit_dws_boca_fee_tmp a
         left join
     (select order_No, max(gst_rate) / 100 gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) c
     ON a.order_No = c.order_No
         left join (select distinct order_No, trans_time
                    from parms.silver_job_sit_correct_trans_order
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
       ;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_attractions_sales_ta USING DELTA AS
select
  NULL AS `id`,
  NULLIF(order_date_special_define, '') AS `source`,
  source AS `country_of_residence`,
  country_of_residence AS `pams_booking_id`,
  pams_booking_id AS `galaxy_order_id`,
  galaxy_order_id AS `order_status`,
  order_status AS `order_date`,
  NULLIF(order_date, '') AS `order_year`,
  order_year AS `order_month`,
  order_month AS `order_week`,
  order_week AS `order_day`,
  order_day AS `validity_start_date`,
  NULLIF(validity_start_date, '') AS `validity_start_year`,
  validity_start_year AS `validity_start_quarter`,
  validity_start_quarter AS `validity_start_month`,
  validity_start_month AS `validity_start_week`,
  validity_start_week AS `validity_start_day`,
  validity_start_day AS `show_time`,
  NULLIF(show_time, '') AS `offer_code`,
  offer_code AS `age_group`,
  age_group AS `theme_park`,
  theme_park AS `day_admission`,
  day_admission AS `ticket_type`,
  ticket_type AS `payment_mode`,
  payment_mode AS `delivery_method`,
  delivery_method AS `payment_date`,
  NULLIF(payment_date, '') AS `trans_month`,
  trans_month AS `main_ta_id`,
  main_ta_id AS `create_time`,
  NULLIF(create_time, '') AS `update_time`,
  NULLIF(update_time, '') AS `order_type`,
  order_type AS `sub_customer_name`,
  sub_customer_name AS `sub_customer_id`,
  sub_customer_id AS `offer_name`,
  offer_name AS `offer_quantity_ordered`,
  offer_quantity_ordered AS `offer_quantity_issued`,
  offer_quantity_issued AS `offer_unit_price`,
  offer_unit_price AS `total_offer_amount_excl_gst`,
  total_offer_amount_excl_gst AS `total_offer_gst_amount`,
  total_offer_gst_amount AS `total_offer_amount_incl_gst`,
  total_offer_amount_incl_gst AS `offer_commission_amount_excl_gst`,
  offer_commission_amount_excl_gst AS `offer_commission_gst_amount`,
  offer_commission_gst_amount AS `offer_commission_amount_inc_gst`,
  offer_commission_amount_inc_gst AS `settlement_type`,
  settlement_type AS `payment_reference_id`,
  payment_reference_id AS `invoice_no`,
  invoice_no AS `created_by`,
  created_by AS `user_role_for_created`,
  user_role_for_created AS `process_by`,
  process_by AS `user_role_for_process`,
  user_role_for_process AS `ta_reference_no`,
  ta_reference_no AS `theme_park_name`,
  substr(theme_park_name, 1, 127) AS `customer_name`,
  customer_name AS `pams_customer_id`,
  pams_customer_id AS `trans_time`,
  gst_rate AS `gst_rate`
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
             product_No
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
               product_No) a1;
