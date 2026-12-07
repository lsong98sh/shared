--*****************************************
-- pams_reports_fixed_commission_3.1
--*****************************************


--report 1
insert
overwrite table rws_pams_report_prd.dws_Sales_Incentive_Report partition (ds)
select case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end                                                                             as source
     , a.country                                                                    as country_of_residence
     , a.market                                                                     as ta_market
     , a.DICT_NAME_ta_market_name                                                   as ta_market_name
     , a.company_name                                                               as customer_name
     , a.ta_id                                                                      as customer_id
     , a.galaxy_customer_id
     , a.plucode                                                                    as plu
     , a.PluDescription                                                             as plu_description
     , a.OFFER_IDENTIFIER                                                           as offer_code
     --,a.content_value as item_description
     , a.offer_description                                                          as item_description
     , a.order_no                                                                   as pams_booking_id
     , case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end                                                                             as galaxy_order_id
     , a.Park                                                                       as theme_park
     , substr(a.ValidFrom, 1, 4)                                                    as visit_year
     , decode(substr(a.ValidFrom, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12', 'DEC') as visit_month
     , NULLIF(a.ValidFrom, '')                                                      as visit_start_date
     , NULLIF(a.SessionTime, '')                                                    as show_time
     , substr(a.trans_time, 1, 4)                                                   as order_open_year
     --,substr(CONVERT(VARCHAR(10),a.trans_time,110),1,4) as order_open_month
     , decode(substr(a.trans_time, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12', 'DEC') as order_open_month
     , to_char(to_date(a.trans_time, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')              as order_int_month
     , NULLIF(substr(a.trans_time, 1, 10), '')                                      as order_open_date
     , decode(a.trans_status, 'Complete', 'Confirmed', a.trans_status)              as order_status
     , a.AgeGroup                                                                   as age_group
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * --a.quantity_ordered as quantity_ordered
       a.ticket_qty                                                                 as quantity_ordered
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.product_basic_price                                                         as ticket_price
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * --a.quantity_ordered * a.product_basic_price as total_amount
       a.ticket_qty * a.product_basic_price                                         as total_amount
     , a.sales_person                                                               as account_manager
     , a.main_ta_id
     , getdate()                                                                    as create_time
     , getdate()                                                                    as update_time
     , a.ta_name                                                                    as sub_customer_name
     , a.trans_order_customer_ta_id                                                 as sub_customer_id
     , a.offer_name
     --,a.commission_type as incentive_scheme_name --2020-12-08 upd
     , a.commission_name                                                            as incentive_scheme_name
     , a.trans_type                                                                 as order_type
     --,a.sum_offer_qty as offer_quantity_ordered
     , a.calcu_offer_qty                                                            as offer_quantity_ordered
     , a.ParkName                                                                   as theme_park_name
     --,${bizdate}
     , a.ds
from rws_pams_report_prd.dws_Sales_Incentive_Report_tmp3 a
where a.ds = '100031';


--report 2
insert
overwrite table rws_pams_report_prd.dws_Attendance_Incentive_Report_P partition (ds)
select case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end                                                                             as source
     , a.country                                                                    as country_of_residence
     , a.market                                                                     as ta_market
     , a.DICT_NAME_ta_market_name                                                   as ta_market_name
     , a.category                                                                   as category_type
     , a.DICT_NAME_category_name                                                    as category_name
     , a.customer_group
     , a.DICT_NAME_customer_group_name                                              as customer_group_name
     , a.company_name                                                               as customer_name
     , a.ta_id                                                                      as customer_id
     , a.galaxy_customer_id
     , a.plucode                                                                    as plu
     , a.PluDescription                                                             as plu_description
     , a.OFFER_IDENTIFIER                                                           as offer_code
     --,a.content_value as item_description
     , a.offer_description                                                          as item_description
     , a.order_no                                                                   as pams_booking_id
     , case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end                                                                             as galaxy_order_id
     , a.Park                                                                       as theme_park
     , substr(a.ValidFrom, 1, 4)                                                    as visit_year
     , decode(substr(a.ValidFrom, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12', 'DEC') as visit_month
     , NULLIF(a.ValidFrom, '')                                                      as visit_start_date
     , NULLIF(a.SessionTime, '')                                                    as show_time
     , substr(a.trans_time, 1, 4)                                                   as order_open_year
     --,substr(CONVERT(VARCHAR(10),a.trans_time,110),1,4) as order_open_month
     , decode(substr(a.trans_time, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12',
              'DEC')                                                                as order_open_month
     , to_char(to_date(a.trans_time, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')              as order_int_month
     , NULLIF(substr(a.trans_time, 1, 10), '')                                      as order_open_date
     , decode(a.trans_status, 'Complete', 'Confirmed', a.trans_status)              as order_status
     , substr(to_char(DATEADD(to_date(a.commodity_status_time, 'yyyy-mm-dd hh:mi:ss'), -1, 'dd'), 'yyyy-mm-dd'), 1,
              4)                                                                    as attendance_year
     , decode(
        substr(to_char(DATEADD(to_date(a.commodity_status_time, 'yyyy-mm-dd hh:mi:ss'), -1, 'dd'), 'yyyy-mm-dd'), 6, 2)
    , '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12',
        'DEC')                                                                      as attendance_month
     , NULLIF(to_char(DATEADD(to_date(a.commodity_status_time, 'yyyy-mm-dd hh:mi:ss'), -1, 'dd'),
                      'yyyy-mm-dd'), '')                                            as attendance_date
     , a.AgeGroup
     -- ,a.sum_attendance_number as no_of_attendance
     , a.sum_attendance_number                                                      as no_of_attendance
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * a.product_basic_price                                                         as ticket_price
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       (a.sum_fee_net_amount - a.sum_tax_amount)                                    as admission_revenue_exc_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
           * a.sum_commission_fee_amount -
       a.sum_commission_tax_amount                                                  as fixed_commission_amount_excl_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       a.sum_commission_tax_amount                                                  as fixed_commission_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       a.sum_commission_fee_amount                                                  as fixed_commission_inc_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
       (a.sum_fee_net_amount - a.sum_tax_amount - a.sum_commission_fee_amount)      as net_admission_revenue
     , a.sales_person                                                               as account_manager
     , a.eligible
     , a.main_ta_id
     , getdate()                                                                    as create_time
     , getdate()                                                                    as update_time
     , a.ta_name                                                                    as sub_customer_name
     , a.trans_order_customer_ta_id                                                 as sub_customer_id
     , a.offer_name
     --,a.commission_type as incentive_scheme_name -- 2020-12-08
     , a.commission_name                                                            as incentive_scheme_name
     , a.trans_type                                                                 as order_type
     , a.ParkName                                                                   as theme_park_name
     --,${bizdate}
     , a.ds
from rws_pams_report_prd.dws_Attendance_Incentive_Report_P_tmp2 a

where a.ds = '100031';



--report3, 3-1
--对于Refund，费用是正，佣金已经是负了。。
--2021-03-10，根据客户需求，新增对报表数据异常的处理，如果客户对订单录了异常处理，则transaction_date需要取入单的日期，即redressBCInPCC，
--同时加上了旧的数据，由业务侧备份在表rws_pams_report_prd.report_fixed_commission_support
insert
overwrite table rws_pams_report_prd.dws_Fixed_Commission_Report_RWS partition (ds)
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
                               nvl(a.commission_status_time, a.trans_time)) --可能存在退佣金还没审批，commission_status_time为空的情况，空就存交易时间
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
     -- ,a.fee_id as confirmation_commission_no
     , case
           when a.partnersInvoiceNo = 'CCP0000231383' Then ''
           else a.partnersInvoiceNo end                                as confirmation_commission_no
     -- ,case when a.sum_commission_fee_amount = 0
     --         then ''
     --       else a.bci_no
     --       end  as bci_no
     -- ,case when a.sum_commission_fee_amount = 0
     --         then ''
     --       else a.pcc_no
     --       end  as pcc_no
     , a.bci_no
     , a.pcc_no
     , a.plucode                                                       as plu
     , a.PluDescription                                                as plu_description
     , a.OFFER_IDENTIFIER                                              as offer_code
     , a.offer_name
     --,a.content_value as item_description
     , a.offer_description                                             as item_description
     , a.AgeGroup                                                      as age_group
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
    --  case when a.gst_indicator = 'N'
    --         then a.sum_fee_net_amount
    --       when a.gst_indicator = 'Y' 
    --         then (a.sum_fee_net_amount - a.sum_tax_amount)
    --       end as total_amount_excl_gst
       (a.sum_fee_net_amount - a.sum_tax_amount)                       as total_amount_excl_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    *
    --  case when a.gst_indicator = 'N'
    --         then 0
    --       when a.gst_indicator = 'Y' 
    --         then a.sum_tax_amount
    --       end as total_gst_amount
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
    --  case when a.gst_indicator = 'N'
    --         then b.sum_fee_net_amount
    --       when a.gst_indicator = 'Y' 
    --         then (b.sum_fee_net_amount - b.sum_tax_amount)
    --       end as invoice_amount_excl_gst
    --  (b.sum_fee_net_amount - b.sum_tax_amount) as invoice_amount_excl_gst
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
    --  case when a.gst_indicator = 'N'
    --         then 0
    --       when a.gst_indicator = 'Y' 
    --         then b.sum_tax_amount
    --       end as gst_amount
    -- b.sum_tax_amount as gst_amount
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
    * --b.sum_fee_net_amount as invoice_amount_incl_gst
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
    * --a.ticket_quantity as ticket_quantity
    --a.sum_product_qty as ticket_quantity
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
    * --a.offer_qty as offer_quantity
    --e.sum_offer_qty as offer_quantity
       a.calcu_offer_qty                                               as offer_quantity
     , (a.sum_commission_fee_amount - a.sum_commission_tax_amount)     as commission_amount_excl_gst
     , a.sum_commission_tax_amount                                     as commission_gst_amount
     , a.sum_commission_fee_amount                                     as commission_amount_inc_gst
     --20200921 根据Juewei需求修改，Fixed 场景offer commission有专门的计算逻辑，其它场景plu commission等于offer commission
     , case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
               then (b.sum_commission_fee_amount - b.sum_commission_tax_amount)
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end                                                                as offer_commission_amount_excl_gst
     , case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
               then b.sum_commission_tax_amount
           else a.sum_commission_tax_amount
    end                                                                as offer_comision_gst
     , case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
               then b.sum_commission_fee_amount
           else a.sum_commission_fee_amount
    end                                                                as offer_commission_amount_inc_gst
     -- ,(b.sum_commission_fee_amount - b.sum_commission_tax_amount) as offer_commission_amount_excl_gst
     -- ,b.sum_commission_tax_amount as offer_comision_gst
     -- ,b.sum_commission_fee_amount as offer_commission_amount_inc_gst
     -- ,(a.sum_commission_fee_amount - a.sum_commission_tax_amount) as offer_commission_amount_excl_gst
     -- ,a.sum_commission_tax_amount as offer_comision_gst
     -- ,a.sum_commission_fee_amount as offer_commission_amount_inc_gst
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
    --a.product_basic_price as offer_price
    --e.offer_price
       a.calcu_offer_unit_price                                        as offer_price
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * --(a.sum_commission_fee_amount / a.ticket_quantity) as commission_rate_per_ticket_inc_gst
    --  (a.sum_commission_fee_amount 
    --   / 
    --   case when a.sum_NumOfPaxReal > 0
    --         then --a.calcu_offer_qty
    --              a.sum_product_qty
    --       else a.sum_product_qty
    --       end) as commission_rate_per_ticket_inc_gst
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
    * --(a.sum_commission_fee_amount / a.offer_qty) as commission_rate_per_offer_inc_gst
    --  (b.sum_commission_fee_amount 
    --   / --a.calcu_offer_qty
    --   case when a.sum_NumOfPaxReal > 0
    --         then a.calcu_offer_qty
    --              --a.sum_product_qty
    --       else a.calcu_offer_qty
    --       end          
    -- ) as commission_rate_per_offer_inc_gst
       case
           when a.sum_NumOfPaxReal > 0
               then (a.sum_commission_fee_amount / a.calcu_offer_qty)
           --else ( b.sum_commission_fee_amount / a.calcu_offer_qty )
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
     , a.ds
from rws_pams_report_prd.dws_fixed_commission_rws_tmp3 a
         left join
     rws_pams_report_prd.dws_fixed_commission_rws_tmp4 b
     on a.order_no = b.order_no
         and a.offer_no = b.offer_no
         and nvl(a.fee_id, 0) = nvl(b.fee_id, 0)
         and b.ds = '100031'
         left join
     rws_pams_report_prd.dws_fixed_commission_rws_tmp5 c
     on a.order_no = c.order_no
         and nvl(a.fee_id, 0) = nvl(c.fee_id, 0)
         and c.ds = '100031'
         left join
     rws_pams_report_prd.dws_fixed_commission_rws_tmp6 d
     on a.order_no = d.order_no
         and a.plucode = d.plucode
         and a.ticket_price = d.ticket_price
         and nvl(a.fee_id, 0) = nvl(d.fee_id, 0)
         and d.ds = '100031'
         left join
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
                  from rws_pams_report_prd.report_fixed_commission_support
                  where (
                      bci_no like '%R'
                          or pcc_no like '%R'
                      )
                    and ds = '100031'
                  union all
                  select distinct order_no                                                        pams_booking_id,
                                  to_char(to_date(spec_value, 'yyyymmdd'), 'yyyy-mm-dd hh:mi:ss') transaction_date
                  from rws_pams_report_prd.dtp_pams_trans_trans_order_spec
                  where spec_name = 'redressBCInPCC'
                    and ds = '100031') a) t
      where t.rm = 1) e
     on a.order_no = e.pams_booking_id
         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f
                   on a.order_No = f.order_No
         left join
     (select distinct filename, relation_no
      from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a) g
     on case when length(a.bci_no) > 0 then a.bci_no else a.pcc_No end = g.filename
         left join
     (select order_No, max(gst_rate) gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_order_gst_rate_tmp
      group by order_No, ds) h
     on a.order_No = h.order_NO

where a.ds = '100031'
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
       a.ds
from rws_pams_report_prd.report_fixed_commission_support a
         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f1
                   on a.pams_booking_id = f1.order_No
         left join
     (select distinct filename, relation_no
      from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a) g
     on case when length(a.bci_no) > 0 then a.bci_no else a.pcc_No end = g.filename
         left join
     (select order_No, max(gst_rate) gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_order_gst_rate_tmp
      group by order_No, ds) h
     on a.pams_booking_id = h.order_NO

where a.ds = '100031'
;


--report3, 3-2
insert
overwrite table rws_pams_report_prd.dws_Fixed_Commission_Report_TA partition (ds)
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
                               nvl(a.commission_status_time, a.trans_time)) --可能存在退佣金还没审批，commission_status_time为空的情况，空就存交易时间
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
     -- ,a.fee_id as confirmation_commission_no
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
           when a.BundleName is not null -- Bundle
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
           when a.BundleName is not null -- Bundle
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
    * --a.sum_fee_net_amount as invoice_amount_incl_gst
    --c.sum_fee_net_amount as invoice_amount_incl_gst
       case
           when a.Package_Flag = 'Y'
               then b.sum_fee_net_amount
           when a.AttractionGroupType = 'Multiple' and (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null)
               and a.Package_Flag = 'N'
               then d.sum_fee_net_amount
           when a.BundleName is not null -- Bundle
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
     -- ,a.attr_fixedspeedtypekey as commission_speed_type_key
     -- ,a.attr_fixedgstspeedtypekey as gst_speed_type_key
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
    * --a.offer_qty as offer_quantity
       a.calcu_offer_qty                                               as offer_quantity
     , case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
               then (b.sum_commission_fee_amount - b.sum_commission_tax_amount)
           else (a.sum_commission_fee_amount - a.sum_commission_tax_amount)
    end                                                                as offer_commission_amount_excl_gst
     , case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
               then b.sum_commission_tax_amount
           else a.sum_commission_tax_amount
    end                                                                as offer_comision_gst
     , case
           when a.AttractionGroupType = 'Fixed'
               and a.voucheronly = 'No' --and a.tickettype <> 'Voucher'
               then b.sum_commission_fee_amount
           else a.sum_commission_fee_amount
    end                                                                as offer_commission_amount_inc_gst
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * --c.sum_fee_net_amount / a.offer_qty as offer_price
       a.calcu_offer_unit_price                                        as offer_price
     , case
           when a.trans_type = 'refund'
               then -1
           else 1
           end
    * --( a.sum_commission_fee_amount / a.offer_qty) as commission_rate_per_offer_inc_gst
    --  (--a.sum_commission_fee_amount 
    --   b.sum_commission_fee_amount 
    --   / 
    --   case when a.sum_NumOfPaxReal > 0
    --         then --a.calcu_offer_qty
    --              a.sum_product_qty
    --       else a.sum_product_qty
    --       end) as commission_rate_per_ticket_inc_gst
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
     , a.ds
from rws_pams_report_prd.dws_fixed_commission_rws_tmp3_1 a
         left join
     rws_pams_report_prd.dws_fixed_commission_rws_tmp4 b
     on a.order_no = b.order_no
         and a.offer_no = b.offer_no
         and nvl(a.fee_id, 0) = nvl(b.fee_id, 0)
         and b.ds = '100031'
         left join
     rws_pams_report_prd.dws_fixed_commission_rws_tmp5 c
     on a.order_no = c.order_no
         and nvl(a.fee_id, 0) = nvl(c.fee_id, 0)
         and c.ds = '100031'
         left join
     rws_pams_report_prd.dws_fixed_commission_rws_tmp8 d
     on a.order_no = d.order_no
         and a.offer_no = d.offer_no
         and nvl(a.agegroup, 0) = nvl(d.agegroup, 0)
         and nvl(a.park, 0) = nvl(d.park, 0)
         and nvl(a.fee_id, 0) = nvl(d.fee_id, 0)
         and d.ds = '100031'
         left join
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
                  from rws_pams_report_prd.report_fixed_commission_support
                  where (
                      bci_no like '%R'
                          or pcc_no like '%R'
                      )
                    and ds = '100031'
                  union all
                  select distinct order_no                                                        pams_booking_id,
                                  to_char(to_date(spec_value, 'yyyymmdd'), 'yyyy-mm-dd hh:mi:ss') transaction_date
                  from rws_pams_report_prd.dtp_pams_trans_trans_order_spec
                  where spec_name = 'redressBCInPCC'
                    and ds = '100031') a) t
      where t.rm = 1) e
     on a.order_no = e.pams_booking_id
         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f1
                   on a.order_no = f1.order_No
         left join
     (select distinct filename, relation_no
      from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge) g
     on case when length(a.bci_no) > 0 then a.bci_no else a.pcc_No end = g.filename
         left join
     (select order_No, max(gst_rate) gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_order_gst_rate_tmp
      group by order_No, ds) h
     on a.order_No = h.order_NO

where a.ds = '100031'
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
     , a.ds
from rws_pams_report_prd.report_fixed_commission_support a
         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f1
                   on a.pams_booking_id = f1.order_No
         left join
     (select distinct filename, relation_no
      from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a) g
     on case when length(a.bci_no) > 0 then a.bci_no else a.pcc_No end = g.filename
         left join
     (select order_No, max(gst_rate) gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_order_gst_rate_tmp
      group by order_No, ds) h
     on a.pams_booking_id = h.order_NO
where a.ds = '100031'
;

