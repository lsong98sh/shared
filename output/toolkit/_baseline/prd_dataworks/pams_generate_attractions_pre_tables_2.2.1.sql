--*****************************************
-- pams_generate_attractions_pre_tables_2.2.1
--*****************************************

---ADS for report4 , AttractionsSalesReport-RWS & AttractionsSalesReport-TA
--temp table1
--关联两张事实表，其中order_commodity存在booking和refund两种情况，需要关联两次。
--还存在revalidation类型的订单，一共三次
drop table if exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp0;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp0
as
select a.order_no
     , a.offer_id
     , a.offer_no
     , a.offer_price
     , a.relation_order_no
     , a.origin_price
     , a.product_qty
     , a.benefit_voucher_amount --一张票赠送的Voucher金额之和
     , a.benefit_voucher_tax    --一张票赠送的Voucher的GSt之和
     , a.VisualId
     , substr(a.inure_time, 1, 10)                                                  as inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_fee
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
     , a.peoplesoft_ar_account_id
     , a.agent_ta_mapping_ta_id
     , a.ta_id
     , a.market
     , a.sales_person
     , a.company_name
     , a.customer_group
     , a.category
     , a.galaxy_customer_id
     , a.plucode
     , a.rwsreferenceno
     , a.pludescription
     , case
           when a.PackageSpec is not null
               then 'Y'
           else 'N'
    end                                                                             as Package_Flag
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.VisitDate
     , a.NumOfPax
     , a.NumOfPaxReal
     , a.Quantity
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
     , a.Admission
     -- ,nvl(a.item_name,a.TicketType) as TicketType -- 对于package的，item_name是Multiple Park Package，所以不能用item_name作为ticket type
     , nvl(a.TicketType, a.item_name)                                               as TicketType
     , case
           when a.PackageSpec is not null
               then a.item_name
           else ''
    end                                                                             as pkg_TicketType
     , a.offer_identifier
     , a.offer_description
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.AttractionGroupType
     , a.VoucherOnly
     , a.BundleName
     , a.transaction_id
     , a.account_book_type
     , a.account_book_id
     , case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then a.external_order_no
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then a.reference_no
           else ''
    end                                                                             as ta_reference_no
     , a.filename
     , a.gst_reg_no
     , a.product_basic_price
     , a.fee_net_amount
     , a.tax_amount
     , a.offer_qty
     , a.content_value
     , a.delivery_mode
     , a.create_by_role_name_list
     , a.approve_by_role_name_list
     , a.payment_reference_id
     , b.fee_id
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.attendance_number
     , b.commission_type
     , b.commission_status
     , b.commission_status_time
     , case
           when c.tran_type = 'BOOKING_ORDER'
               then a.RwsReferenceNo
           when c.tran_type in ('OFFLINE_TOPUP', 'ONLINE_TOPUP')
               then a.order_no
           when c.tran_type = 'REFUND'
               then a.relation_order_no
           else ''
    end                                                                             as invoice_no
     , a.product_No
     , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_di a
         left outer join
     (select fee_id
           , order_no
           , commodity_inst_id
           , commodity_spec_id
           , commission_type
           , commission_status
           , commission_status_time
           , commission_fee_amount
           , commission_tax_amount
           , attendance_number
           , FixedGstSpeedTypeKey
           , Fixedspeedtypekey
      from rws_pams_report_prd.fct_agent_commission_fee_commodity_di
      where commission_type = 'Fixed'
        and commission_status = 'Fixed_Complete'
        and ds = '100031') b
     on a.order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id
         -- left outer join
--         (
--             select
--                 distinct
--                     REFERENCE_NO
--                     ,tran_type
--             from    rws_pams_report_prd.DTP_PAMS_AGENT_ACCOUNT_book_flow
--             where   tran_type in ('BOOKING_ORDER','OFFLINE_TOPUP', 'ONLINE_TOPUP','REFUND')
--             and     ds = '100031'
--         ) c

--2021-03-25, 同一个订单号BME210316000010，既有BOOKING_ORDER，又有REFUND。 Louis: 因为这个是archivedFailed的订单，系统自动refund的，所以booking BME no = refund BME no
         left outer join
     (select REFERENCE_NO
           , tran_type
      from (select REFERENCE_NO
                 , tran_type
                 , ROW_NUMBER() OVER(PARTITION BY REFERENCE_NO
                                                    ORDER BY case when tran_type = 'BOOKING_ORDER' 
                                                                    then 1  
                                                                  when tran_type = 'REFUND' 
                                                                    then 2 
                                                                  else 3 end asc
                                                    ) RM
            from rws_pams_report_prd.DTP_PAMS_AGENT_ACCOUNT_book_flow a
            where tran_type in ('BOOKING_ORDER', 'OFFLINE_TOPUP', 'ONLINE_TOPUP', 'REFUND')
              and ds = '100031') t
      where rm = 1) c
     on a.order_no = c.REFERENCE_NO

where a.trans_type = 'booking'
  and a.product_type = 'Attraction'
--and     a.trans_status in ('Cancelled','ArchiveFailed','Confirmed','RefundFail','CommissionFail','Complete')
  and a.trans_status in ('Cancelled', 'ArchiveFailed', 'Confirmed', 'Archiving', 'Complete') -- this is correct
  and a.trans_channel = 'Pams'
  and a.ds = '100031'
union all
select a.order_no
     , a.offer_id
     , a.offer_no
     , a.offer_price
     , a.relation_order_no
     , a.origin_price
     , a.product_qty
     , a.benefit_voucher_amount --一张票赠送的Voucher金额之和
     , a.benefit_voucher_tax    --一张票赠送的Voucher的GSt之和
     , a.VisualId
     , substr(a.inure_time, 1, 10)                                                  as inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_fee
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
     , a.peoplesoft_ar_account_id
     , a.agent_ta_mapping_ta_id
     , a.ta_id
     , a.market
     , a.sales_person
     , a.company_name
     , a.customer_group
     , a.category
     , a.galaxy_customer_id
     , a.plucode
     , a.rwsreferenceno
     , a.pludescription
     , case
           when a.PackageSpec is not null
               then 'Y'
           else 'N'
    end                                                                             as Package_Flag
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.VisitDate
     , a.NumOfPax
     , a.NumOfPaxReal
     , a.Quantity
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
     , a.Admission
     -- ,nvl(a.item_name,a.TicketType) as TicketType -- 对于package的，item_name是Multiple Park Package，所以不能用item_name作为ticket type
     , nvl(a.TicketType, a.item_name)                                               as TicketType
     , case
           when a.PackageSpec is not null
               then a.item_name
           else ''
    end                                                                             as pkg_TicketType
     , a.offer_identifier
     , a.offer_description
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.AttractionGroupType
     , a.VoucherOnly
     , a.BundleName
     , a.transaction_id
     , a.account_book_type
     , a.account_book_id
     , case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then a.external_order_no
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then a.reference_no
           else ''
    end                                                                             as ta_reference_no
     , a.filename
     , a.gst_reg_no
     , a.product_basic_price
     , a.fee_net_amount
     , a.tax_amount
     , a.offer_qty
     , a.content_value
     , a.delivery_mode
     , a.create_by_role_name_list
     , a.approve_by_role_name_list
     , a.payment_reference_id
     , b.fee_id
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.attendance_number
     , b.commission_type
     , b.commission_status
     , b.commission_status_time
     , case
           when c.tran_type = 'BOOKING_ORDER'
               then a.RwsReferenceNo
           when c.tran_type in ('OFFLINE_TOPUP', 'ONLINE_TOPUP')
               then a.order_no
           when c.tran_type = 'REFUND'
               then a.relation_order_no
           else ''
    end                                                                             as invoice_no
     , a.product_No
     , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_di a
         left outer join
     (select fee_id
           , order_no
           , commodity_inst_id
           , commodity_spec_id
           , commission_type
           , commission_status
           , commission_status_time
           , commission_fee_amount
           , commission_tax_amount
           , attendance_number
           , FixedGstSpeedTypeKey
           , Fixedspeedtypekey
      from rws_pams_report_prd.fct_agent_commission_fee_commodity_di
      where commission_type = 'Fixed'
        and commission_status = 'Fixed_Refund'
        and ds = '100031') b
     on a.relation_order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id
--2021-03-25, 同一个订单号BME210316000010，既有BOOKING_ORDER，又有REFUND。 Louis: 因为这个是archivedFailed的订单，系统自动refund的，所以booking BME no = refund BME no
         left outer join
     (select REFERENCE_NO
           , tran_type
      from (select REFERENCE_NO
                 , tran_type
                 , ROW_NUMBER() OVER(PARTITION BY REFERENCE_NO
                                                    ORDER BY case when tran_type = 'BOOKING_ORDER' 
                                                                    then 1  
                                                                  when tran_type = 'REFUND' 
                                                                    then 2 
                                                                  else 3 end asc
                                                    ) RM
            from rws_pams_report_prd.DTP_PAMS_AGENT_ACCOUNT_book_flow a
            where tran_type in ('BOOKING_ORDER', 'OFFLINE_TOPUP', 'ONLINE_TOPUP', 'REFUND')
              and ds = '100031') t
      where rm = 1) c
     on a.order_no = c.REFERENCE_NO

where a.trans_type = 'refund'
  and a.product_type = 'Attraction'
--and     a.trans_status in ('Cancelled','ArchiveFailed','Confirmed','RefundFail','CommissionFail','Complete')
  and a.trans_status in ('Cancelled', 'ArchiveFailed', 'Confirmed', 'Archiving', 'Complete')
  and a.trans_channel = 'Pams'
  and a.ds = '100031'
union all
select a.order_no
     , a.offer_id
     , a.offer_no
     , a.offer_price
     , a.relation_order_no
     , a.origin_price
     , a.product_qty
     , a.benefit_voucher_amount --一张票赠送的Voucher金额之和
     , a.benefit_voucher_tax    --一张票赠送的Voucher的GSt之和
     , a.VisualId
     , substr(a.inure_time, 1, 10)                                                  as inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_fee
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
     , a.peoplesoft_ar_account_id
     , a.agent_ta_mapping_ta_id
     , a.ta_id
     , a.market
     , a.sales_person
     , a.company_name
     , a.customer_group
     , a.category
     , a.galaxy_customer_id
     , a.plucode
     , a.rwsreferenceno
     , a.pludescription
     , case
           when a.PackageSpec is not null
               then 'Y'
           else 'N'
    end                                                                             as Package_Flag
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.VisitDate
     , a.NumOfPax
     , a.NumOfPaxReal
     , a.Quantity
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
     , a.Admission
     -- ,nvl(a.item_name,a.TicketType) as TicketType -- 对于package的，item_name是Multiple Park Package，所以不能用item_name作为ticket type
     , nvl(a.TicketType, a.item_name)                                               as TicketType
     , case
           when a.PackageSpec is not null
               then a.item_name
           else ''
    end                                                                             as pkg_TicketType
     , a.offer_identifier
     , a.offer_description
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.AttractionGroupType
     , a.VoucherOnly
     , a.BundleName
     , a.transaction_id
     , a.account_book_type
     , a.account_book_id
     , case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then a.external_order_no
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then a.reference_no
           else ''
    end                                                                             as ta_reference_no
     , a.filename
     , a.gst_reg_no
     , a.product_basic_price
     , a.fee_net_amount
     , a.tax_amount
     , a.offer_qty
     , a.content_value
     , a.delivery_mode
     , a.create_by_role_name_list
     , a.approve_by_role_name_list
     , a.payment_reference_id
     , b.fee_id
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.attendance_number
     , b.commission_type
     , b.commission_status
     , b.commission_status_time
     , case
           when c.tran_type = 'BOOKING_ORDER'
               then a.RwsReferenceNo
           when c.tran_type in ('OFFLINE_TOPUP', 'ONLINE_TOPUP')
               then a.order_no
           when c.tran_type = 'REFUND'
               then a.relation_order_no
           else ''
    end                                                                             as invoice_no
     , a.product_No
     , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_di a
         left outer join
     (select fee_id
           , order_no
           , commodity_inst_id
           , commodity_spec_id
           , commission_type
           , commission_status
           , commission_status_time
           , commission_fee_amount
           , commission_tax_amount
           , attendance_number
           , FixedGstSpeedTypeKey
           , Fixedspeedtypekey
      from rws_pams_report_prd.fct_agent_commission_fee_commodity_di
      where commission_type = 'Fixed'
        and commission_status = 'Fixed_Complete'
        and ds = '100031') b
     on a.relation_order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id
--2021-03-25, 同一个订单号BME210316000010，既有BOOKING_ORDER，又有REFUND。 Louis: 因为这个是archivedFailed的订单，系统自动refund的，所以booking BME no = refund BME no
         left outer join
     (select REFERENCE_NO
           , tran_type
      from (select REFERENCE_NO
                 , tran_type
                 , ROW_NUMBER() OVER(PARTITION BY REFERENCE_NO
                                                    ORDER BY case when tran_type = 'BOOKING_ORDER' 
                                                                    then 1  
                                                                  when tran_type = 'REFUND' 
                                                                    then 2 
                                                                  else 3 end asc
                                                    ) RM
            from rws_pams_report_prd.DTP_PAMS_AGENT_ACCOUNT_book_flow a
            where tran_type in ('BOOKING_ORDER', 'OFFLINE_TOPUP', 'ONLINE_TOPUP', 'REFUND')
              and ds = '100031') t
      where rm = 1) c
     on a.order_no = c.REFERENCE_NO

where a.trans_type in ('revalidation', 'return revalidation')
  and a.product_type = 'Attraction'
--and     a.trans_status in ('Cancelled','ArchiveFailed','Confirmed','RefundFail','CommissionFail','Complete')
  and a.trans_status in ('Cancelled', 'ArchiveFailed', 'Confirmed', 'Archiving', 'Complete')
  and a.trans_channel = 'Pams'
  and a.ds = '100031';

drop table if exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp
as
select a.order_no
     , a.offer_id
     , a.offer_no
     , a.offer_price
     , a.relation_order_no
     , a.origin_price
     , a.product_qty
     , a.benefit_voucher_amount --一张票赠送的Voucher金额之和
     , a.benefit_voucher_tax    --一张票赠送的Voucher的GSt之和
     , a.VisualId
     , a.inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_fee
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
     , a.peoplesoft_ar_account_id
     , a.agent_ta_mapping_ta_id
     , a.ta_id
     , a.market
     , a.sales_person
     , a.company_name
     , a.customer_group
     , a.category
     , a.galaxy_customer_id
     , a.plucode
     , a.rwsreferenceno
     , a.pludescription
     , a.Package_Flag
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.VisitDate
     , a.NumOfPax
     , a.NumOfPaxReal
     , a.Quantity
     , a.agegroup
     , a.Admission
     , a.TicketType
     , a.pkg_TicketType
     , case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           when nvl(a.NumOfPaxReal, 0) > 0
               then g.calcu_offer_qty
           when a.AttractionGroupType in ('Multiple', 'Single') and a.NumOfPaxReal is null
               then d.calcu_offer_qty
           else c.calcu_offer_qty
    end as calcu_offer_qty
     , case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           else a.offer_price
    end as calcu_offer_unit_price
     , a.offer_identifier
     , a.offer_description
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.AttractionGroupType
     , a.VoucherOnly
     , a.BundleName
     , a.transaction_id
     , a.account_book_type
     , a.account_book_id
     , a.ta_reference_no
     , a.filename
     , a.gst_reg_no
     , a.product_basic_price
     , a.fee_net_amount
     , a.tax_amount
     , a.offer_qty
     , a.content_value
     , a.delivery_mode
     , a.create_by_role_name_list
     , a.approve_by_role_name_list
     , a.payment_reference_id
     , a.fee_id
     -- ,a.commission_fee_amount + nvl(b.sum_commission_fee_amount,0) as commission_fee_amount
     -- ,a.commission_tax_amount + nvl(b.sum_commission_tax_amount,0) as commission_tax_amount
     , a.commission_fee_amount
     , a.commission_tax_amount
     -- ,b.sum_fixed_plu_ticket_qty
     -- ,b.sum_fixed_plu_attendance_number
     , a.attendance_number
     , a.commission_type
     , a.commission_status
     , a.commission_status_time
     , a.invoice_no
     , a.product_No
     , a.ds
from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp0 a
         left outer join
     rws_pams_report_prd.dws_calculate_offer_qty_price_tmp c
     on a.order_no = c.order_no
         and a.offer_no = c.offer_no
--and     a.offer_id = c.offer_id
         and c.ds = '100031'
         left outer join
     rws_pams_report_prd.dws_calculate_offer_qty_price_tmp2 d
     on a.order_no = d.order_no
         and a.offer_no = d.offer_no
         and a.plucode = d.plucode
         and a.offer_price = d.offer_price
         and a.validfrom = d.validfrom
         and d.ds = '100031'
         left outer join
     rws_pams_report_prd.dws_calculate_offer_qty_price_tmp3 g
     on a.order_no = g.order_no
         and a.offer_no = g.offer_no
         and a.plucode = g.plucode
         and a.visualid = g.visualid
         and g.ds = '100031'

where a.ds = '100031';

--temp table2
--based on temp1, group by order_no,offer_no,offer_name,offer_qty获取offer_price,offer_unit_price     
drop table if exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp2;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp2
as
select a.order_no
     , a.offer_id
     , a.offer_no
     , a.offer_name
     , a.offer_qty
     , sum(a.fee_net_amount)               as offer_price
     , sum(a.fee_net_amount) / a.offer_qty as offer_unit_price
     , sum(a.fee_net_amount)               as sum_fee_net_amount
     , sum(a.tax_amount)                   as sum_tax_amount
     , sum(a.commission_fee_amount)        as sum_commission_fee_amount
     , sum(a.commission_tax_amount)        as sum_commission_tax_amount
     , a.ds
from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp a
where a.ds = '100031'
group by a.order_no
       , a.offer_id
       , a.offer_no
       , a.offer_name
       , a.offer_qty
       , a.ds;


--temp table3
--based on temp2, group by offer_no, offer_price获取offer_qty
drop table if exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp3;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp3
as
select a.order_no
     , a.offer_no
     , a.offer_unit_price
     , sum(a.offer_qty)                 as offer_qty
     , sum(a.sum_fee_net_amount)        as offer_fee_net_amount
     , sum(a.sum_tax_amount)            as offer_tax_amount
     , sum(a.sum_commission_fee_amount) as offer_commission_fee_amount
     , sum(a.sum_commission_tax_amount) as offer_commission_tax_amount
     , a.ds
from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp2 a
where a.ds = '100031'
group by a.order_no
       , a.offer_no
       , a.offer_unit_price
       , a.ds;


--temp table4
--based on temp, temp2, temp3，关联得到有offer_qty和offer_unit_price的门票明细表
--这里还没有汇总过，对于GT票，还是拆分的
drop table if exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp4;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp4
as
select a.order_no
     , a.offer_id
     , a.offer_no
     , a.origin_price
     , a.product_qty
     , a.benefit_voucher_amount      --一张票赠送的Voucher金额之和
     , a.benefit_voucher_tax         --一张票赠送的Voucher的GSt之和
     , a.VisualId
     , substr(a.inure_time, 1, 10)                                                  as inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_fee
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
     , a.peoplesoft_ar_account_id
     , a.agent_ta_mapping_ta_id
     , a.ta_id
     , a.market
     , a.sales_person
     , a.company_name
     , a.customer_group
     , a.category
     , case
           when a.category in (10, 30, 20)
               then 'Y'
           else 'N'
    end                                                                             as commission_model
     , a.galaxy_customer_id
     , a.plucode
     , a.rwsreferenceno
     , a.pludescription
     , a.Package_Flag
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.NumOfPax
     , a.NumOfPaxReal
     , a.Quantity
     -- ,a.sum_fixed_plu_ticket_qty
     -- ,a.sum_fixed_plu_attendance_number  -- Fixed 票
     -- ,case when a.VisitDate is not null
     --         then 1
     --       else 0
     --       end as quantity_used
     , case
           when nvl(a.NumOfPaxReal, 0) > 0 and nvl(a.attendance_number, 0) > 0 --团体票
               then a.NumOfPaxReal
           when nvl(a.NumOfPaxReal, 0) > 0 and nvl(a.attendance_number, 0) = 0 --团体票
               then 0
           when a.Package_Flag = 'Y' -- Fixed 票
           --then a.sum_fixed_plu_attendance_number
           --then a.sum_fixed_plu_attendance_number/nvl(a.sum_fixed_plu_ticket_qty,0)
               then nvl(a.attendance_number, 0)
           when a.Package_Flag = 'N' and nvl(a.NumOfPaxReal, 0) = 0 --单人票
               then nvl(a.attendance_number, 0)
           else nvl(a.attendance_number, 0)
    end                                                                             as quantity_used
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
     , e.Day_Admission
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
     , a.transaction_id
     , a.account_book_type
     , a.account_book_id
     , a.ta_reference_no
     , a.filename
     , case
           when a.gst_reg_no is null or a.gst_reg_no = ''
               then 'N'
           else 'Y'
    end                                                                             as gst_indicator
     , a.product_basic_price
     , a.fee_net_amount
     , a.tax_amount
     , a.content_value
     , a.delivery_mode
     , a.create_by_role_name_list
     , a.approve_by_role_name_list
     , a.payment_reference_id
     , a.invoice_no
     , a.fee_id
     , a.commission_fee_amount
     , a.commission_tax_amount
     , a.attendance_number
     , a.commission_type
     , a.commission_status
     , a.commission_status_time
     , d.card_type
     , b.offer_price
     , b.offer_unit_price
     , c.offer_qty                   -- 这里是汇总之后得到的offer_qty,后续不能再sum了
     , c.offer_fee_net_amount        -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_net_amount,后续不能再sum了
     , c.offer_tax_amount            -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_tax_amount,后续不能再sum了
     , c.offer_commission_fee_amount --这里是group by offer_no, offer_price汇总之后得到的offer commission_fee_amount,后续不能再sum了
     , c.offer_commission_tax_amount --这里是group by offer_no, offer_price汇总之后得到的offer commission_tax_amount,后续不能再sum了
     , a.product_no
     , a.ds
from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp a
         inner join
     rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp2 b
     on a.order_no = b.order_no
         and a.offer_id = b.offer_id
         and a.offer_no = b.offer_no
         and a.offer_name = b.offer_name
         and a.offer_qty = b.offer_qty
         and b.ds = '100031'
         inner join
     rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp3 c
     on a.order_no = c.order_no
         and a.offer_no = c.offer_no
         and b.offer_unit_price = c.offer_unit_price
         and c.ds = '100031'
         left outer join
     (select distinct a.external_order_no
                    , c.card_type
      from rws_pams_report_prd.DTP_PAMS_PAYMT_PAYMENT_order a
               inner join
           rws_pams_report_prd.DTP_PAMS_PAYMT_PAYMENT_sub_order b
           on a.id = b.payment_order_id
               and b.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_PAYMT_PAYMENT_gateway_config c
           on b.payment_gateway_id = c.id
               and c.ds = '100031'

      where a.ds = '100031') d
     on a.order_no = d.external_order_no
         left outer join
     rws_pams_report_prd.DTP_PAMS_MAPPING_TICKEt_type_admission e
     on nvl(a.Admission, a.TicketType) = e.Ticket_type
         and e.ds = '100031'
where a.ds = '100031';


--temp table5
--based on temp table4汇总group by
drop table if exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp5;
create table if not exists rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp5
as
select a.order_no
     , a.offer_no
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
     , a.product_basic_price
     , a.calcu_offer_qty
     , a.calcu_offer_unit_price
     , sum(a.product_qty)                    as sum_product_qty
     , a.fee_net_amount                      as ticket_price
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
     , sum(nvl(a.benefit_voucher_amount, 0)) as sum_plu_benefit_voucher_amount--同个订单中，相同plu的票，赠送的Voucher金额之和
     , sum(nvl(a.benefit_voucher_tax, 0))    as sum_plu_benefit_voucher_tax--同个订单中，相同plu的票，赠送的Voucher的GST之和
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
     , a.offer_fee_net_amount
     , a.offer_tax_amount
     , a.offer_commission_fee_amount                                          --这里是group by offer_no, offer_price汇总之后得到的offer commission_fee_amount,后续不能再sum了
     , a.offer_commission_tax_amount                                          --这里是group by offer_no, offer_price汇总之后得到的offer commission_tax_amount,后续不能再sum了
     , sum(a.fee_net_amount)                 as sum_fee_net_amount
     , sum(a.tax_amount)                     as sum_tax_amount
     , sum(a.commission_fee_amount)          as sum_commission_fee_amount
     , sum(a.commission_tax_amount)          as sum_commission_tax_amount
     , nvl(sum(a.NumOfPaxReal), count(*))    as ticket_quantity
     , sum(a.NumOfPaxReal)                   as sum_NumOfPaxReal
     , sum(a.quantity_used)                  as sum_quantity_used
     , a.product_No
     , a.ds
from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp4 a
where a.ds = '100031'
  and (a.AttractionGroupType <> 'Fixed' or a.AttractionGroupType is null)
group by a.order_no
       , a.offer_no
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
       , a.product_basic_price
       --,nvl(a.sum_voucher_price,0)
       , a.fee_net_amount
       --,a.origin_price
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
       , a.offer_unit_price
       -- ,a.offer_qty -- 这里是汇总之后得到的offer_qty,后续不能再sum了
       , a.offer_fee_net_amount        -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_net_amount,后续不能再sum了
       , a.offer_tax_amount            -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_tax_amount,后续不能再sum了
       , a.offer_commission_fee_amount --这里是group by offer_no, offer_price汇总之后得到的offer commission_fee_amount,后续不能再sum了
       , a.offer_commission_tax_amount --这里是group by offer_no, offer_price汇总之后得到的offer commission_tax_amount,后续不能再sum了
       , a.product_No
       , a.ds
union all
select a.order_no
     , a.offer_no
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
     , a.product_basic_price
     , a.calcu_offer_qty
     , a.calcu_offer_unit_price
     , sum(a.product_qty)                    as sum_product_qty
     , a.fee_net_amount                      as ticket_price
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
     , sum(nvl(a.benefit_voucher_amount, 0)) as sum_plu_benefit_voucher_amount--同个订单中，相同plu的票，赠送的Voucher金额之和
     , sum(nvl(a.benefit_voucher_tax, 0))    as sum_plu_benefit_voucher_tax--同个订单中，相同plu的票，赠送的Voucher的GST之和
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
     , a.offer_fee_net_amount
     , a.offer_tax_amount
     , a.offer_commission_fee_amount                                          --这里是group by offer_no, offer_price汇总之后得到的offer commission_fee_amount,后续不能再sum了
     , a.offer_commission_tax_amount                                          --这里是group by offer_no, offer_price汇总之后得到的offer commission_tax_amount,后续不能再sum了
     , sum(a.fee_net_amount)                 as sum_fee_net_amount
     , sum(a.tax_amount)                     as sum_tax_amount
     , sum(a.commission_fee_amount)          as sum_commission_fee_amount
     , sum(a.commission_tax_amount)          as sum_commission_tax_amount
     , nvl(sum(a.NumOfPaxReal), count(*))    as ticket_quantity
     , sum(a.NumOfPaxReal)                   as sum_NumOfPaxReal
     , sum(a.quantity_used)                  as sum_quantity_used
     , null                                     product_No
     , a.ds
from rws_pams_report_prd.dws_Attractions_Sales_Report_rws_tmp4 a
where a.ds = '100031'
  and a.AttractionGroupType = 'Fixed'
group by a.order_no
       , a.offer_no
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
       , a.product_basic_price
       --,nvl(a.sum_voucher_price,0)
       , a.fee_net_amount
       --,a.origin_price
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
       , a.offer_unit_price
       -- ,a.offer_qty -- 这里是汇总之后得到的offer_qty,后续不能再sum了
       , a.offer_fee_net_amount        -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_net_amount,后续不能再sum了
       , a.offer_tax_amount            -- 这里是group by offer_no, offer_price汇总之后得到的offer fee_tax_amount,后续不能再sum了
       , a.offer_commission_fee_amount --这里是group by offer_no, offer_price汇总之后得到的offer commission_fee_amount,后续不能再sum了
       , a.offer_commission_tax_amount --这里是group by offer_no, offer_price汇总之后得到的offer commission_tax_amount,后续不能再sum了
       , a.ds;

