--*****************************************
-- pams_generate_attractions_pre_tables_2.2.2

--*****************************************

--temp table6
--based on temp table4汇总group by
drop table if exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp6;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp6
as
select a.order_no
     , a.offer_no
     , a.product_basic_price
     , a.fee_id
     , a.inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.payment_mode
     , a.payment_time
     , a.create_by
     , a.approve_by
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
     , a.main_ta_name
     , a.country
     , a.offer_name
     , a.calcu_offer_qty
     , a.calcu_offer_unit_price
     , a.sum_product_qty
     , cast(a.ticket_price as double) as ticket_price
     , a.peoplesoft_ar_account_id
     , a.agent_ta_mapping_ta_id
     , a.ta_id
     , a.market
     , a.sales_person
     , a.company_name
     , a.customer_group
     , a.category
     , a.commission_model
     , a.galaxy_customer_id
     , a.gst_indicator
     , a.plucode
     , a.rwsreferenceno
     , a.pludescription
     , a.Package_Flag
     , a.sum_plu_benefit_voucher_amount --同个订单中，相同plu的票，赠送的Voucher金额之和
     , a.sum_plu_benefit_voucher_tax    --同个订单中，相同plu的票，赠送的Voucher的GST之和
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.agegroup
     , a.Day_Admission
     , a.TicketType
     , a.pkg_TicketType
     , a.offer_identifier
     , a.offer_description
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.AttractionGroupType
     , a.VoucherOnly
     , a.BundleName
     , a.ta_reference_no
     , a.content_value
     , a.delivery_mode
     , a.create_by_role_name_list
     , a.approve_by_role_name_list
     , a.payment_reference_id
     , a.invoice_no
     , a.commission_type
     , a.commission_status_time
     , a.card_type
     , a.offer_price
     -- ,a.offer_qty
     , a.offer_fee_net_amount           -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_net_amount,后续不能再sum了
     , a.offer_tax_amount               -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_tax_amount,后续不能再sum了
     , a.offer_commission_fee_amount    --这里是group by offer_no, offer_price汇总之后得到的offer commission_fee_amount,后续不能再sum了
     , a.offer_commission_tax_amount    --这里是group by offer_no, offer_price汇总之后得到的offer commission_tax_amount,后续不能再sum了
     , a.sum_fee_net_amount
     , a.sum_tax_amount
     , a.sum_commission_fee_amount
     , a.sum_commission_tax_amount
     , a.ticket_quantity
     , a.sum_NumOfPaxReal
     , a.sum_quantity_used
     , a.product_No
     , a.ds
from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp5 a

where (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null)
  and a.ds = '100031'
union all
select a.order_no
     , a.offer_no
     , a.product_basic_price
     , a.fee_id
     , a.inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.payment_mode
     , a.payment_time
     , a.create_by
     , a.approve_by
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
     , a.main_ta_name
     , a.country
     , a.offer_name
     , a.calcu_offer_qty
     , a.calcu_offer_unit_price
     , sum(a.sum_product_qty)                as sum_product_qty
     , sum(a.ticket_price)                   as ticket_price
     , a.peoplesoft_ar_account_id
     , a.agent_ta_mapping_ta_id
     , a.ta_id
     , a.market
     , a.sales_person
     , a.company_name
     , a.customer_group
     , a.category
     , a.commission_model
     , a.galaxy_customer_id
     , a.gst_indicator
     , a.plucode
     , a.rwsreferenceno
     , a.pludescription
     , a.Package_Flag
     , sum(a.sum_plu_benefit_voucher_amount) as sum_plu_benefit_voucher_amount --同个订单中，相同plu的票，赠送的Voucher金额之和
     , sum(a.sum_plu_benefit_voucher_tax)    as sum_plu_benefit_voucher_tax    --同个订单中，相同plu的票，赠送的Voucher的GST之和
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.agegroup
     , a.Day_Admission
     , a.TicketType
     , a.pkg_TicketType
     , a.offer_identifier
     , a.offer_description
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.AttractionGroupType
     , a.VoucherOnly
     , a.BundleName
     , a.ta_reference_no
     , a.content_value
     , a.delivery_mode
     , a.create_by_role_name_list
     , a.approve_by_role_name_list
     , a.payment_reference_id
     , a.invoice_no
     , a.commission_type
     , a.commission_status_time
     , a.card_type
     , a.offer_price
     -- ,sum(a.offer_qty) as offer_qty
     , a.offer_fee_net_amount                                                  -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_net_amount,后续不能再sum了
     , a.offer_tax_amount                                                      -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_tax_amount,后续不能再sum了
     , a.offer_commission_fee_amount                                           --这里是group by offer_no, offer_price汇总之后得到的offer commission_fee_amount,后续不能再sum了
     , a.offer_commission_tax_amount                                           --这里是group by offer_no, offer_price汇总之后得到的offer commission_tax_amount,后续不能再sum了
     , sum(a.sum_fee_net_amount)             as sum_fee_net_amount
     , sum(a.sum_tax_amount)                 as sum_tax_amount
     -- ,a.sum_commission_fee_amount
     -- ,a.sum_commission_tax_amount
     , sum(a.sum_commission_fee_amount)      as sum_commission_fee_amount
     , sum(a.sum_commission_tax_amount)      as sum_commission_tax_amount
     , sum(a.ticket_quantity)                as ticket_quantity
     , sum(a.sum_NumOfPaxReal)               as sum_NumOfPaxReal
     , sum(a.sum_quantity_used)              as sum_quantity_used
     , a.product_No
     , a.ds
from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp5 a

where a.sum_NumOfPaxReal > 0
  and a.ds = '100031'
group by a.order_no
       , a.offer_no
       , a.product_basic_price
       , a.fee_id
       , a.inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.payment_mode
       , a.payment_time
       , a.create_by
       , a.approve_by
       , a.trans_order_customer_ta_id
       , a.ta_name
       , a.main_ta_id
       , a.main_ta_name
       , a.country
       , a.offer_name
       , a.calcu_offer_qty
       , a.calcu_offer_unit_price
       --,a.ticket_price
       , a.peoplesoft_ar_account_id
       , a.agent_ta_mapping_ta_id
       , a.ta_id
       , a.market
       , a.sales_person
       , a.company_name
       , a.customer_group
       , a.category
       , a.commission_model
       , a.galaxy_customer_id
       , a.gst_indicator
       , a.plucode
       , a.rwsreferenceno
       , a.pludescription
       , a.Package_Flag
       , a.park
       , a.ParkName
       , a.sessiontime
       , a.ValidFrom
       , a.agegroup
       , a.Day_Admission
       , a.TicketType
       , a.pkg_TicketType
       , a.offer_identifier
       , a.offer_description
       , a.DICT_NAME_category_name
       , a.DICT_NAME_customer_group_name
       , a.DICT_NAME_ta_market_name
       , a.ORDER_SOURCE_CHANNEL
       , a.AttractionGroupType
       , a.VoucherOnly
       , a.BundleName
       , a.ta_reference_no
       , a.content_value
       , a.delivery_mode
       , a.create_by_role_name_list
       , a.approve_by_role_name_list
       , a.payment_reference_id
       , a.invoice_no
       , a.commission_type
       , a.commission_status_time
       , a.card_type
       , a.offer_price
       , a.offer_fee_net_amount        -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_net_amount,后续不能再sum了
       , a.offer_tax_amount            -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_tax_amount,后续不能再sum了
       , a.offer_commission_fee_amount --这里是group by offer_no, offer_price汇总之后得到的offer commission_fee_amount,后续不能再sum了
       , a.offer_commission_tax_amount --这里是group by offer_no, offer_price汇总之后得到的offer commission_tax_amount,后续不能再sum了
       , a.product_No
       , a.ds;


--temp table4
--基于temp3取order_no,offer_no的fixed_commission,和fee_net_amount汇聚
drop table if exists rws_pams_report_prd.dws_Attractions_Sales_sum_tmp4;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_sum_tmp4
as
select t.order_no
     , t.offer_no
     , t.fee_id
     , sum(t.sum_fee_net_amount)        as sum_fee_net_amount        --order_no,offer_no level,sum
     , sum(t.sum_tax_amount)            as sum_tax_amount            --order_no,offer_no level,sum
     , sum(t.sum_commission_fee_amount) as sum_commission_fee_amount--order_no,offer_no level,sum
     , sum(t.sum_commission_tax_amount) as sum_commission_tax_amount --order_no,offer_no level,sum
     -- ,sum(t.sum_offer_qty) as sum_offer_qty --order_no,offer_no level,sum
     , t.ds
from (select order_no
           , offer_no
           , fee_id
           , sum_fee_net_amount
           , sum_tax_amount
           , sum_commission_fee_amount
           , sum_commission_tax_amount
           , ds
      from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp6
      where ds = '100031'
         --  union all
         --  select  order_no
         --          ,offer_no
         --          ,fee_id
         --          ,delivery_total_amount
         --          ,0
         --          ,0
         --          ,0
         --          ,ds
         --  from    rws_pams_report_prd.dws_boca_fee_tmp
         --  where   ds = '100031'
     ) t
group by t.order_no
       , t.offer_no
       , t.fee_id
       , t.ds;

--temp table5
--基于temp3取order_no的payment汇聚
drop table if exists rws_pams_report_prd.dws_Attractions_Sales_sum_tmp5;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_sum_tmp5
as
select t.order_no
     , t.fee_id
     , sum(t.sum_fee_net_amount) as sum_fee_net_amount--order_no level,sum
     , sum(t.sum_tax_amount)     as sum_tax_amount    --order_no level,sum
     , t.ds
from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp6 t
where t.ds = '100031'
group by t.order_no
       , t.fee_id
       , t.ds;

--temp table6
--基于temp3取order_no,plu的payment汇聚
drop table if exists rws_pams_report_prd.dws_Attractions_Sales_sum_tmp6;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_sum_tmp6
as
select t.order_no
     , t.plucode
     , t.ticket_price
     , t.fee_id
     , sum(t.sum_fee_net_amount)                 as sum_fee_net_amount
     , sum(t.sum_tax_amount)                     as sum_tax_amount
     , sum(t.sum_fee_net_amount_exclude_voucher) as sum_fee_net_amount_exclude_voucher
     , t.ds
from (select t.order_no
           , t.plucode
           , t.ticket_price
           , t.fee_id
           -- ,sum(t.sum_fee_net_amount) as sum_fee_net_amount--order_no,plu level,sum
           -- ,sum(t.sum_tax_amount) as sum_tax_amount --order_no,plu level,sum
           , case
                 when t.AttractionGroupType = 'Multiple'
                     and (t.sum_NumOfPaxReal = 0 or t.sum_NumOfPaxReal is null)
                     and t.tickettype <> 'Voucher'
                     then sum(t.sum_fee_net_amount + t.sum_plu_benefit_voucher_amount)
                 else sum(t.sum_fee_net_amount)
        end                            as sum_fee_net_amount--order_no,plu level,sum
           , case
                 when t.AttractionGroupType = 'Multiple' and (t.sum_NumOfPaxReal = 0 or t.sum_NumOfPaxReal is null)
                     and t.tickettype <> 'Voucher'
                     then sum(t.sum_tax_amount + t.sum_plu_benefit_voucher_tax)
                 else sum(t.sum_tax_amount)
        end                            as sum_tax_amount --order_no,plu level,sum
           --Add on 2021-06-10
           , sum(t.sum_fee_net_amount) as sum_fee_net_amount_exclude_voucher--order_no,plu level,sum
           , t.ds
      from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp6 t
      where t.ds = '100031'
      group by t.order_no
             , t.plucode
             , t.ticket_price
             , t.fee_id
             , t.AttractionGroupType
             , t.sum_NumOfPaxReal
             , t.tickettype
             , t.ds) t
group by t.order_no
       , t.plucode
       , t.ticket_price
       , t.fee_id
       , t.ds;


--temp table8
--基于temp3取order_no,offer_no,agegroup的fee_net_amount汇聚
drop table if exists rws_pams_report_prd.dws_Attractions_Sales_sum_tmp8;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_sum_tmp8
as
select t.order_no
     , t.offer_no
     , t.agegroup
     , t.park
     , t.fee_id
     , sum(t.sum_fee_net_amount) as sum_fee_net_amount
     , sum(t.sum_tax_amount)     as sum_tax_amount
     , t.ds
from (select t.order_no
           , t.offer_no
           , t.agegroup
           , t.park
           , t.fee_id
           -- ,sum(t.sum_fee_net_amount) as sum_fee_net_amount--order_no,plu level,sum
           -- ,sum(t.sum_tax_amount) as sum_tax_amount --order_no,plu level,sum
           , case
                 when t.AttractionGroupType = 'Multiple'
                     and (t.sum_NumOfPaxReal = 0 or t.sum_NumOfPaxReal is null)
                     and t.tickettype <> 'Voucher'
                     then sum(t.sum_fee_net_amount + t.sum_plu_benefit_voucher_amount)
                 else sum(t.sum_fee_net_amount)
        end as sum_fee_net_amount--order_no,plu level,sum
           , case
                 when t.AttractionGroupType = 'Multiple' and (t.sum_NumOfPaxReal = 0 or t.sum_NumOfPaxReal is null)
                     and t.tickettype <> 'Voucher'
                     then sum(t.sum_tax_amount + t.sum_plu_benefit_voucher_tax)
                 else sum(t.sum_tax_amount)
        end as sum_tax_amount    --order_no,plu level,sum
           , t.ds
      from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp6 t
      where t.ds = '100031'
      group by t.order_no
             , t.offer_no
             , t.agegroup
             , t.park
             , t.fee_id
             , t.AttractionGroupType
             , t.sum_NumOfPaxReal
             , t.tickettype
             , t.ds) t
group by t.order_no
       , t.offer_no
       , t.agegroup
       , t.park
       , t.fee_id
       , t.ds;

--temp table for TA report
--based on rws temp table4汇总group by
drop table if exists rws_pams_report_prd.dws_Attractions_Sales_Report_TA_tmp;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_Report_TA_tmp
as
select a.order_no
     , a.offer_no
     , a.fee_id
     -- ,a.inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.payment_mode
     , a.payment_time
     , a.create_by
     , a.approve_by
     , a.ta_id
     , a.company_name
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
     , a.country
     , a.offer_name
     , a.calcu_offer_qty
     , a.calcu_offer_unit_price
     , a.sum_NumOfPaxReal
     , sum(a.sum_product_qty)                                             as sum_product_qty
     , a.gst_indicator
     , a.rwsreferenceno
     , a.Package_Flag
     -- ,a.park
     -- ,a.ParkName
     , concat_ws(',', sort_array(split(wm_concat(';', a.park), ';')))     as park
     , concat_ws(',', sort_array(split(wm_concat(';', a.ParkName), ';'))) as ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.agegroup
     -- ,a.Day_Admission
     -- ,a.TicketType
     , a.offer_identifier
     , a.ta_reference_no
     , a.delivery_mode
     , a.create_by_role_name_list
     , a.approve_by_role_name_list
     , a.payment_reference_id
     , a.ORDER_SOURCE_CHANNEL
     , a.AttractionGroupType
     , a.voucheronly
     , a.BundleName
     , a.invoice_no

     , a.card_type
     --,a.offer_unit_price
     -- ,a.offer_qty -- 这里是汇总之后得到的offer_qty,后续不能再sum了
     , a.offer_fee_net_amount                                                                          -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_net_amount,后续不能再sum了
     , a.offer_tax_amount                                                                              -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_tax_amount,后续不能
     , sum(a.sum_commission_fee_amount)                                   as sum_commission_fee_amount --order_no,offer_no level,sum
     , sum(a.sum_commission_tax_amount)                                   as sum_commission_tax_amount --order_no,offer_no level,sum
     , a.product_No
     , a.ds
from (select a.order_no
           , a.offer_no
           , a.fee_id
           -- ,a.inure_time
           , a.trans_type
           , a.trans_channel
           , a.trans_status
           , a.comments
           , a.trans_time
           , a.payment_mode
           , a.payment_time
           , a.create_by
           , a.approve_by
           , a.ta_id
           , a.company_name
           , a.trans_order_customer_ta_id
           , a.ta_name
           , a.main_ta_id
           , a.country
           , a.offer_name
           , a.calcu_offer_qty                   calcu_offer_qty
           , a.calcu_offer_unit_price
           , a.sum_NumOfPaxReal
           , sum(a.sum_product_qty)           as sum_product_qty
           , a.gst_indicator
           , a.rwsreferenceno
           , a.Package_Flag
           , a.park
           , a.ParkName
           , a.sessiontime
           , a.ValidFrom
           , a.agegroup
           -- ,a.Day_Admission
           -- ,a.TicketType
           , a.offer_identifier
           , a.ta_reference_no
           , a.delivery_mode
           , a.create_by_role_name_list
           , a.approve_by_role_name_list
           , a.payment_reference_id
           , a.ORDER_SOURCE_CHANNEL
           , a.AttractionGroupType
           , a.voucheronly
           , a.BundleName
           , a.invoice_no

           , a.card_type
           --,a.offer_unit_price
           -- ,a.offer_qty -- 这里是汇总之后得到的offer_qty,后续不能再sum了
           , a.offer_fee_net_amount                                        -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_net_amount,后续不能再sum了
           , a.offer_tax_amount                                            -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_tax_amount,
           , sum(a.sum_commission_fee_amount) as sum_commission_fee_amount --order_no,offer_no level,sum
           , sum(a.sum_commission_tax_amount) as sum_commission_tax_amount
           , a.product_No
           , a.ds
      from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp6 a
      where a.TicketType not in ('Voucher', 'Others', 'MP MARKER')
        and a.plucode not in ('SEABTPPTABSRVA00ED01') --2021-05-04, Jira 2190
        and a.VoucherOnly = 'No'
        and a.ds = '100031'
      group by a.order_no
             , a.offer_no
             , a.fee_id
             -- ,a.inure_time
             , a.trans_type
             , a.trans_channel
             , a.trans_status
             , a.comments
             , a.trans_time
             , a.payment_mode
             , a.payment_time
             , a.create_by
             , a.approve_by
             , a.ta_id
             , a.company_name
             , a.trans_order_customer_ta_id
             , a.ta_name
             , a.main_ta_id
             , a.country
             , a.offer_name
             , a.calcu_offer_qty
             , a.calcu_offer_unit_price
             , a.sum_NumOfPaxReal
             , a.gst_indicator
             , a.rwsreferenceno
             , a.Package_Flag
             , a.park
             , a.ParkName
             , a.sessiontime
             , a.ValidFrom
             , a.agegroup
             -- ,a.Day_Admission
             -- ,a.TicketType
             , a.offer_identifier
             , a.ta_reference_no
             , a.delivery_mode
             , a.create_by_role_name_list
             , a.approve_by_role_name_list
             , a.payment_reference_id
             , a.ORDER_SOURCE_CHANNEL
             , a.AttractionGroupType
             , a.voucheronly
             , a.BundleName
             , a.invoice_no
             , a.card_type
             , a.offer_fee_net_amount -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_net_amount,后续不能再sum了
             , a.offer_tax_amount     -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_tax_amount,
             , a.product_No
             , a.ds) a
group by a.order_no
       , a.offer_no
       , a.fee_id
       -- ,a.inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.payment_mode
       , a.payment_time
       , a.create_by
       , a.approve_by
       , a.ta_id
       , a.company_name
       , a.trans_order_customer_ta_id
       , a.ta_name
       , a.main_ta_id
       , a.country
       , a.offer_name
       , a.calcu_offer_qty
       , a.calcu_offer_unit_price
       , a.sum_NumOfPaxReal
       , a.gst_indicator
       , a.rwsreferenceno
       , a.Package_Flag
       , a.sessiontime
       , a.ValidFrom
       , a.agegroup
       , a.offer_identifier
       , a.ta_reference_no
       , a.delivery_mode
       , a.create_by_role_name_list
       , a.approve_by_role_name_list
       , a.payment_reference_id
       , a.ORDER_SOURCE_CHANNEL
       , a.AttractionGroupType
       , a.voucheronly
       , a.BundleName
       , a.invoice_no
       , a.card_type
       , a.offer_fee_net_amount
       , a.offer_tax_amount
       , a.product_No
       , a.ds

union all
--Voucher的数据，这里不能合并park
select a.order_no
     , a.offer_no
     , a.fee_id
     -- ,a.inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.payment_mode
     , a.payment_time
     , a.create_by
     , a.approve_by
     , a.ta_id
     , a.company_name
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
     , a.country
     , a.offer_name
     , a.calcu_offer_qty                   calcu_offer_qty
     , a.calcu_offer_unit_price
     , a.sum_NumOfPaxReal
     , sum(a.sum_product_qty)           as sum_product_qty
     , a.gst_indicator
     , a.rwsreferenceno
     , a.Package_Flag
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.agegroup
     -- ,a.Day_Admission
     -- ,a.TicketType
     , a.offer_identifier
     , a.ta_reference_no
     , a.delivery_mode
     , a.create_by_role_name_list
     , a.approve_by_role_name_list
     , a.payment_reference_id
     , a.ORDER_SOURCE_CHANNEL
     , a.AttractionGroupType
     , a.voucheronly
     , a.BundleName
     , a.invoice_no

     , a.card_type
     --,a.offer_unit_price
     -- ,a.offer_qty -- 这里是汇总之后得到的offer_qty,后续不能再sum了
     , a.offer_fee_net_amount                                        -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_net_amount,后续不能再sum了
     , a.offer_tax_amount                                            -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_tax_amount,后续不能
     , sum(a.sum_commission_fee_amount) as sum_commission_fee_amount --order_no,offer_no level,sum
     , sum(a.sum_commission_tax_amount) as sum_commission_tax_amount --order_no,offer_no level,sum
     , a.product_No
     , a.ds
from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp6 a
where --a.TicketType <> 'Voucher'
  --( a.VoucherOnly = 'Yes' or  (a.TicketType not in ('Voucher','Others','MP MARKER') and a.VoucherOnly = 'No') )
    a.VoucherOnly = 'Yes'
  and a.ds = '100031'
group by a.order_no
       , a.offer_no
       , a.fee_id
       -- ,a.inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.payment_mode
       , a.payment_time
       , a.create_by
       , a.approve_by
       , a.ta_id
       , a.company_name
       , a.trans_order_customer_ta_id
       , a.ta_name
       , a.main_ta_id
       , a.country
       , a.offer_name
       , a.calcu_offer_qty
       , a.calcu_offer_unit_price
       , a.sum_NumOfPaxReal
       , a.gst_indicator
       , a.rwsreferenceno
       , a.Package_Flag
       , a.park
       , a.ParkName
       , a.sessiontime
       , a.ValidFrom
       , a.agegroup
       , a.offer_identifier
       , a.ta_reference_no
       , a.delivery_mode
       , a.create_by_role_name_list
       , a.approve_by_role_name_list
       , a.payment_reference_id
       , a.ORDER_SOURCE_CHANNEL
       , a.AttractionGroupType
       , a.voucheronly
       , a.BundleName
       , a.invoice_no
       , a.card_type
       --,a.offer_unit_price
       -- ,a.offer_qty -- 这里是汇总之后得到的offer_qty,后续不能再sum了
       , a.offer_fee_net_amount -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_net_amount,后续不能再sum了
       , a.offer_tax_amount     -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_tax_amount,后续不能
       , a.product_No
       , a.ds;