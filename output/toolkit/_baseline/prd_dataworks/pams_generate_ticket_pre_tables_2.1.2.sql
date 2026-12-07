--*****************************************
-- pams_generate_ticket_pre_tables_2.1.2

--upd 2021-01-17 可能由于dataphin版本变更，代码文件突然不能保存和执行，所以将2.1 拆分成2.1.1和2.1.2
--*****************************************

--temp table7
--基于temp取offer_qty,offer_price
drop table if exists rws_pams_report_prd.dws_fixed_commission_rws_tmp7;
create table if not exists rws_pams_report_prd.dws_fixed_commission_rws_tmp7
as
select tt.order_no
     , tt.offer_no
     , tt.fee_id
     , tt.offer_price
     , tt.ds
     , sum(offer_qty) as sum_offer_qty
from (select t.order_no
           , t.fee_id
           , t.offer_no
           , t.offer_id
           , t.offer_qty
           , sum(t.fee_net_amount) as offer_price
           , t.ds
      from rws_pams_report_prd.dws_fixed_commission_rws_tmp t
      where t.ds = '100031'
      group by t.order_no
             , t.fee_id
             , t.offer_no
             , t.offer_id
             , t.offer_qty
             , t.ds) tt
group by tt.order_no
       , tt.fee_id
       , tt.offer_no
       , tt.offer_price
       , tt.ds;

--temp table8
--基于temp3取order_no,offer_no,agegroup的fee_net_amount汇聚
drop table if exists rws_pams_report_prd.dws_fixed_commission_rws_tmp8;
create table if not exists rws_pams_report_prd.dws_fixed_commission_rws_tmp8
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
      from rws_pams_report_prd.dws_fixed_commission_rws_tmp3 t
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



---ADS for report1
--for report1 01Sales Incentive Report-PAMS   ,  temp table1
--关联两张事实表，其中order_commodity存在booking和refund两种情况，需要关联两次。
--由于该表中存在PKG PLU和item plu，所以关联到订单-产品表之后，只会显示pkg plu的数据和单个plu的数据，不会显示item plu的数据，整体数据会变少。
drop table if exists rws_pams_report_prd.dws_Sales_Incentive_Report_tmp;
create table if not exists rws_pams_report_prd.dws_Sales_Incentive_Report_tmp
as
select a.order_no
     , a.offer_no
     , a.VisualId
     , a.product_basic_price
     , a.product_qty
     , substr(a.inure_time, 1, 10)                                                  as inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_fee
     , a.payment_mode
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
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
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
     , a.offer_identifier
     , a.offer_description
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.transaction_id
     , a.account_book_type
     , a.account_book_id
     , a.filename
     , a.gst_reg_no
     , a.fee_net_amount
     , a.tax_amount
     , a.offer_qty
     , a.TicketType
     , a.VoucherOnly
     , a.NumOfPaxReal
     , a.AttractionGroupType
     , a.offer_price
     , b.fee_id
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.commission_type
     , b.commission_status
     , b.commission_status_time
     , c.commission_name
     , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_di a
         inner join
     (select fee_id
           , order_no
           , commodity_inst_id
           , commodity_spec_id
           , commission_type
           , commission_status
           , commission_status_time
           , commission_fee_amount
           , commission_tax_amount
      from rws_pams_report_prd.fct_agent_commission_fee_commodity_di
      where commission_type = 'Tiered'
        and commission_status = 'Tiered_Complete'
        -- 2020-12-08 JueWei 确认去掉审批
        -- and     status = 'Complete' -- Tiered 类型的佣金需要审批，所以这里需要加上状态。 Fixed类型的佣金不需要审批。
        -- and     commodity_status = 'Isuse' -- -- 2020-12-08 去掉
        and ds = '100031') b
     on a.order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id
         left outer join
     (select a.order_no
           , a.commodity_inst_id
           , e.commission_name
      from rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_order_commodity a
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_order_commodity_catalog b
           on a.order_no = b.order_no
               and b.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_commodity_catalog c
           on b.commodity_path = c.commodity_path
               and c.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_commodity_binding d
           on c.commodity_catalog_id = d.commodity_catalog_id
               and d.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_template e
           on d.tpl_id = e.tpl_id
               and e.ds = '100031'

      where a.ds = '100031'
      group by a.order_no
             , a.commodity_inst_id
             , e.commission_name) c
     on case
            when a.trans_type = 'booking'
                then a.order_no
            when a.trans_type in ('refund', 'revalidation')
                then a.relation_order_no
            end = c.order_no
         and a.VisualId = c.commodity_inst_id

where a.trans_status in ('Confirmed', 'Complete')
  and a.trans_channel = 'Pams'
  and a.ds = '100031'
union all
select a.order_no
     , a.offer_no
     , a.VisualId
     , a.product_basic_price
     , a.product_qty
     , substr(a.inure_time, 1, 10)                                                  as inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_fee
     , a.payment_mode
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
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
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
     , a.offer_identifier
     , a.offer_description
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.transaction_id
     , a.account_book_type
     , a.account_book_id
     , a.filename
     , a.gst_reg_no
     , a.fee_net_amount
     , a.tax_amount
     , a.offer_qty
     , a.TicketType
     , a.VoucherOnly
     , a.NumOfPaxReal
     , a.AttractionGroupType
     , a.offer_price
     , b.fee_id
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.commission_type
     , b.commission_status
     , b.commission_status_time
     , c.commission_name
     , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_di a
         inner join
     (select fee_id
           , order_no
           , commodity_inst_id
           , commodity_spec_id
           , commission_type
           , commission_status
           , commission_status_time
           , commission_fee_amount
           , commission_tax_amount
      from rws_pams_report_prd.fct_agent_commission_fee_commodity_di
      where commission_type = 'Tiered'
        and commission_status = 'Tiered_Refund'
        -- 2020-12-08 JueWei 确认去掉审批
        -- and     status = 'Complete'
        -- and     commodity_status = 'Isuse'  -- 2020-12-08 去掉
        and ds = '100031') b
     on a.relation_order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id
         left outer join
     (select a.order_no
           , a.commodity_inst_id
           , e.commission_name
      from rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_order_commodity a
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_order_commodity_catalog b
           on a.order_no = b.order_no
               and b.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_commodity_catalog c
           on b.commodity_path = c.commodity_path
               and c.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_commodity_binding d
           on c.commodity_catalog_id = d.commodity_catalog_id
               and d.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_template e
           on d.tpl_id = e.tpl_id
               and e.ds = '100031'

      where a.ds = '100031'
      group by a.order_no
             , a.commodity_inst_id
             , e.commission_name) c
     on case
            when a.trans_type = 'booking'
                then a.order_no
            when a.trans_type in ('refund', 'revalidation')
                then a.relation_order_no
            end = c.order_no
         and a.VisualId = c.commodity_inst_id

where a.trans_status in ('Confirmed', 'Complete')
  and a.trans_channel = 'Pams'
  and a.ds = '100031';


--temp table2
--加上calcu_offer_qty和calcu_offer_unit_price
drop table if exists rws_pams_report_prd.dws_Sales_Incentive_Report_tmp2;
create table if not exists rws_pams_report_prd.dws_Sales_Incentive_Report_tmp2
as
select a.order_no
     , a.product_basic_price
     , a.product_qty
     , substr(a.inure_time, 1, 10) as inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
     , a.country
     , a.offer_name
     , a.ta_id
     , a.market
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.sales_person
     , a.company_name
     , a.galaxy_customer_id
     , a.plucode
     , a.rwsreferenceno
     , a.pludescription
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.agegroup
     , a.offer_identifier
     , a.offer_description
     , a.TicketType
     , a.VoucherOnly
     , a.NumOfPaxReal
     , a.commission_type
     , case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           when nvl(a.NumOfPaxReal, 0) > 0
               then d.calcu_offer_qty
           when a.AttractionGroupType in ('Multiple', 'Single') and a.NumOfPaxReal is null
               then c.calcu_offer_qty
           else b.calcu_offer_qty
    end                            as calcu_offer_qty
     , case
           when a.TicketType in ('Voucher', 'Others') and a.VoucherOnly = 'No'
               then null
           else a.offer_price
    end                            as calcu_offer_unit_price
     , a.commission_name
     , a.ds
from rws_pams_report_prd.dws_Sales_Incentive_Report_tmp a
         left outer join
     rws_pams_report_prd.dws_calculate_offer_qty_price_tmp b
     on a.order_no = b.order_no
         and a.offer_no = b.offer_no
         and b.ds = '100031'
         left outer join
     rws_pams_report_prd.dws_calculate_offer_qty_price_tmp2 c
     on a.order_no = c.order_no
         and a.offer_no = c.offer_no
         and a.plucode = c.plucode
         and c.ds = '100031'
         left outer join
     rws_pams_report_prd.dws_calculate_offer_qty_price_tmp3 d
     on a.order_no = d.order_no
         and a.offer_no = d.offer_no
         and a.plucode = d.plucode
         and a.visualid = d.visualid
         and d.ds = '100031'

where a.ds = '100031';


--temp table3
--对order product按order_no, offer_no, plu,product_basic_price做汇聚
drop table if exists rws_pams_report_prd.dws_Sales_Incentive_Report_tmp3;
create table if not exists rws_pams_report_prd.dws_Sales_Incentive_Report_tmp3
as
select a.order_no
     , a.product_basic_price
     , sum(a.product_qty) as sum_product_qty
     , case
           when sum(nvl(a.NumOfPaxReal, 0)) > 0
               then a.calcu_offer_qty
           else sum(a.product_qty)
    end                   as ticket_qty
     , a.inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
     , a.country
     , a.offer_name
     , a.ta_id
     , a.market
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.sales_person
     , a.company_name
     , a.galaxy_customer_id
     , a.plucode
     , a.rwsreferenceno
     , a.pludescription
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.agegroup
     , a.offer_identifier
     , a.offer_description
     , a.TicketType
     , a.VoucherOnly
     , a.commission_type
     , a.calcu_offer_qty
     , a.calcu_offer_unit_price
     , a.commission_name
     , a.ds
from rws_pams_report_prd.dws_Sales_Incentive_Report_tmp2 a
where a.ds = '100031'
group by a.order_no
       , a.product_basic_price
       , a.inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.trans_order_customer_ta_id
       , a.ta_name
       , a.main_ta_id
       , a.country
       , a.offer_name
       , a.ta_id
       , a.market
       , a.DICT_NAME_ta_market_name
       , a.ORDER_SOURCE_CHANNEL
       , a.sales_person
       , a.company_name
       , a.galaxy_customer_id
       , a.plucode
       , a.rwsreferenceno
       , a.pludescription
       , a.park
       , a.ParkName
       , a.sessiontime
       , a.ValidFrom
       , a.agegroup
       , a.offer_identifier
       , a.offer_description
       , a.TicketType
       , a.VoucherOnly
       , a.commission_type
       , a.calcu_offer_qty
       , a.calcu_offer_unit_price
       , a.commission_name
       , a.ds;

--temp table for TA
drop table if exists rws_pams_report_prd.dws_Sales_Incentive_Report_tmp_ta;
create table if not exists rws_pams_report_prd.dws_Sales_Incentive_Report_tmp_ta
as
----非Voucher的数据，对于多公园的需要合并park
select a.order_no
     , a.product_basic_price
     , sum(a.sum_product_qty)                                             as sum_product_qty
     , a.inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.main_ta_id
     , a.country
     , a.company_name
     , a.ta_id
     , a.offer_name
     , a.ORDER_SOURCE_CHANNEL
     , a.galaxy_customer_id
     , a.rwsreferenceno
     , concat_ws(',', sort_array(split(wm_concat(';', a.park), ';')))     as park
     , concat_ws(',', sort_array(split(wm_concat(';', a.ParkName), ';'))) as ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.agegroup
     , a.offer_identifier
     , a.commission_type
     , a.commission_name
     , a.calcu_offer_qty
     , a.calcu_offer_unit_price
     , a.ds
from rws_pams_report_prd.dws_Sales_Incentive_Report_tmp3 a
where --( a.VoucherOnly = 'Yes' or  (a.TicketType not in ('Voucher','Others','MP MARKER') and a.VoucherOnly = 'No') )
    a.TicketType not in ('Voucher', 'Others', 'MP MARKER')
  and a.VoucherOnly = 'No'
  and a.ds = '100031'
group by a.order_no
       , a.product_basic_price
       , a.inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.main_ta_id
       , a.country
       , a.company_name
       , a.ta_id
       , a.offer_name
       , a.ORDER_SOURCE_CHANNEL
       , a.galaxy_customer_id
       , a.rwsreferenceno
       , a.sessiontime
       , a.ValidFrom
       , a.agegroup
       , a.offer_identifier
       , a.commission_type
       , a.commission_name
       , a.calcu_offer_qty
       , a.calcu_offer_unit_price
       , a.ds
union all
--Voucher的数据，这里不能合并park
select a.order_no
     , a.product_basic_price
     , sum(a.sum_product_qty) as sum_product_qty
     , a.inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.main_ta_id
     , a.country
     , a.company_name
     , a.ta_id
     , a.offer_name
     , a.ORDER_SOURCE_CHANNEL
     , a.galaxy_customer_id
     , a.rwsreferenceno
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.agegroup
     , a.offer_identifier
     , a.commission_type
     , a.commission_name
     , a.calcu_offer_qty
     , a.calcu_offer_unit_price
     , a.ds
from rws_pams_report_prd.dws_Sales_Incentive_Report_tmp3 a
where --( a.VoucherOnly = 'Yes' or  (a.TicketType not in ('Voucher','Others','MP MARKER') and a.VoucherOnly = 'No') )
    a.VoucherOnly = 'Yes'
  and a.ds = '100031'
group by a.order_no
       , a.product_basic_price
       , a.inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.main_ta_id
       , a.country
       , a.company_name
       , a.ta_id
       , a.offer_name
       , a.ORDER_SOURCE_CHANNEL
       , a.galaxy_customer_id
       , a.rwsreferenceno
       , a.park
       , a.ParkName
       , a.sessiontime
       , a.ValidFrom
       , a.agegroup
       , a.offer_identifier
       , a.commission_type
       , a.commission_name
       , a.calcu_offer_qty
       , a.calcu_offer_unit_price
       , a.ds;

---ADS for report2
--for report2 AttendanceIncentiveReport-P , temp table1
drop table if exists rws_pams_report_prd.dws_Attendance_Incentive_Report_P_tmp;
create table if not exists rws_pams_report_prd.dws_Attendance_Incentive_Report_P_tmp
as
select a.order_no
     , a.product_basic_price
     , substr(a.inure_time, 1, 10)                                                  as inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
     , a.country
     , a.offer_name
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
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.VisitDate
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
     , a.offer_identifier
     , a.offer_description
     , a.TicketType
     , a.VoucherOnly
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.fee_net_amount
     , a.tax_amount
     , a.NumOfPaxReal
     , case
           when a.NumOfPaxReal > 0
               then 'Y'
           else 'N'
    end                                                                             as Golden_ticket_Flag
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.attendance_number
     , case
           when b.commission_type = 'Attendance'
               then 'Y'
           else 'N'
    end                                                                             as eligible
     , b.commission_type
     , b.commodity_status
     , substr(b.commodity_status_time, 1, 10) || ' 00:00:00'                        as commodity_status_time
     , c.commission_name
     , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_di a
         inner join
     (select fee_id
           , order_no
           , commodity_inst_id
           , commodity_spec_id
           , commission_type
           , commodity_status
           , commodity_status_time
           , commission_fee_amount
           , commission_tax_amount
           , attendance_number
      from rws_pams_report_prd.fct_agent_commission_fee_commodity_di
      where ds = '100031'
        -- 2020-12-08 JueWei 确认取type = Attendance
        and commission_type = 'Attendance'
        and commission_status = 'Attendance_Complete') b
     on a.order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id
         left outer join
     (select a.order_no
           , a.commodity_inst_id
           , e.commission_name
      from rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_order_commodity a
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_order_commodity_catalog b
           on a.order_no = b.order_no
               and b.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_commodity_catalog c
           on b.commodity_path = c.commodity_path
               and c.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_commodity_binding d
           on c.commodity_catalog_id = d.commodity_catalog_id
               and d.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_template e
           on d.tpl_id = e.tpl_id
               and e.ds = '100031'

      where a.ds = '100031'
      group by a.order_no
             , a.commodity_inst_id
             , e.commission_name) c
     on case
            when a.trans_type = 'booking'
                then a.order_no
            when a.trans_type in ('refund', 'revalidation')
                then a.relation_order_no
            end = c.order_no
         and a.VisualId = c.commodity_inst_id

where a.trans_status in ('Confirmed', 'Complete')
  and a.trans_channel = 'Pams'
  and a.ds = '100031'
union all
select a.order_no
     , a.product_basic_price
     , substr(a.inure_time, 1, 10)                                                  as inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
     , a.country
     , a.offer_name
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
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.VisitDate
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
     , a.offer_identifier
     , a.offer_description
     , a.TicketType
     , a.VoucherOnly
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.fee_net_amount
     , a.tax_amount
     , a.NumOfPaxReal
     , case
           when a.NumOfPaxReal > 0
               then 'Y'
           else 'N'
    end                                                                             as Golden_ticket_Flag
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.attendance_number
     , case
           when b.commission_type = 'Attendance'
               then 'Y'
           else 'N'
    end                                                                             as eligible
     , b.commission_type
     , b.commodity_status
     , substr(b.commodity_status_time, 1, 10) || ' 00:00:00'                        as commodity_status_time
     , c.commission_name
     , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_di a
         inner join
     (select fee_id
           , order_no
           , commodity_inst_id
           , commodity_spec_id
           , commission_type
           , commodity_status
           , commodity_status_time
           , commission_fee_amount
           , commission_tax_amount
           , attendance_number
      from rws_pams_report_prd.fct_agent_commission_fee_commodity_di
      where ds = '100031'
        -- 2020-12-08 JueWei 确认取type = Attendance
        and commission_type = 'Attendance'
        and commission_status = 'Attendance_Refund') b
     on a.relation_order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id
         left outer join
     (select a.order_no
           , a.commodity_inst_id
           , e.commission_name
      from rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_order_commodity a
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_order_commodity_catalog b
           on a.order_no = b.order_no
               and b.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_commodity_catalog c
           on b.commodity_path = c.commodity_path
               and c.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_commodity_binding d
           on c.commodity_catalog_id = d.commodity_catalog_id
               and d.ds = '100031'
               inner join
           rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_COMMISSION_template e
           on d.tpl_id = e.tpl_id
               and e.ds = '100031'

      where a.ds = '100031'
      group by a.order_no
             , a.commodity_inst_id
             , e.commission_name) c
     on case
            when a.trans_type = 'booking'
                then a.order_no
            when a.trans_type in ('refund', 'revalidation')
                then a.relation_order_no
            end = c.order_no
         and a.VisualId = c.commodity_inst_id

where a.trans_status in ('Confirmed', 'Complete')
  and a.trans_channel = 'Pams'
  and a.ds = '100031';

--temp table2
--对order product按order_no, offer_no, plu,product_basic_price做汇聚
drop table if exists rws_pams_report_prd.dws_Attendance_Incentive_Report_P_tmp2;
create table if not exists rws_pams_report_prd.dws_Attendance_Incentive_Report_P_tmp2
as
select a.order_no
     , a.product_basic_price
     , substr(a.inure_time, 1, 10)  as inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
     , a.country
     , a.offer_name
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
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.agegroup
     , a.VisitDate
     , a.offer_identifier
     , a.offer_description
     , a.TicketType
     , a.VoucherOnly
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.DICT_NAME_ta_market_name
     , a.ORDER_SOURCE_CHANNEL
     , a.Golden_ticket_Flag
     , a.commodity_status_time
     , sum(a.fee_net_amount)        as sum_fee_net_amount
     , sum(a.tax_amount)            as sum_tax_amount
     , sum(a.commission_fee_amount) as sum_commission_fee_amount
     , sum(a.commission_tax_amount) as sum_commission_tax_amount
     , case
           when sum(nvl(a.NumOfPaxReal, 0)) > 0 and sum(a.attendance_number) > 0
               then sum(nvl(a.NumOfPaxReal, 0))
           else sum(a.attendance_number)
    end                             as sum_attendance_number
     , a.eligible
     , a.commission_type
     , a.commission_name
     , a.ds
from rws_pams_report_prd.dws_Attendance_Incentive_Report_P_tmp a
where a.ds = '100031'
group by a.order_no
       , a.product_basic_price
       , inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.trans_order_customer_ta_id
       , a.ta_name
       , a.main_ta_id
       , a.country
       , a.offer_name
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
       , a.park
       , a.ParkName
       , a.sessiontime
       , a.ValidFrom
       , a.agegroup
       , a.VisitDate
       , a.offer_identifier
       , a.offer_description
       , a.TicketType
       , a.VoucherOnly
       , a.DICT_NAME_category_name
       , a.DICT_NAME_customer_group_name
       , a.DICT_NAME_ta_market_name
       , a.ORDER_SOURCE_CHANNEL
       , a.Golden_ticket_Flag
       , a.commodity_status_time
       , a.eligible
       , a.commission_type
       , a.commission_name
       , a.ds;

--temp table for TA
drop table if exists rws_pams_report_prd.dws_Attendance_Incentive_Report_P_tmp_ta;
create table if not exists rws_pams_report_prd.dws_Attendance_Incentive_Report_P_tmp_ta
as
----非Voucher的数据，对于多公园的需要合并park
select a.order_no
     , a.inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.main_ta_id
     , a.country
     , a.company_name
     , a.ta_id
     , a.offer_name
     , a.rwsreferenceno
     , concat_ws(',', sort_array(split(wm_concat(';', a.park), ';')))     as park
     , concat_ws(',', sort_array(split(wm_concat(';', a.ParkName), ';'))) as ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.agegroup
     , a.VisitDate
     , a.offer_identifier
     , a.ORDER_SOURCE_CHANNEL
     , a.commodity_status_time
     , case
           when a.Golden_ticket_Flag = 'Y'
               then --a.sum_attendance_number
               sum(a.sum_attendance_number) / count(1)
           else sum(a.sum_attendance_number)
    end                                                                   as sum_attendance_number
     , a.eligible
     , a.commission_type
     , a.commission_name
     , a.ds
from rws_pams_report_prd.dws_Attendance_Incentive_Report_P_tmp2 a
where --( a.VoucherOnly = 'Yes' or  (a.TicketType not in ('Voucher','Others','MP MARKER') and a.VoucherOnly = 'No') )
    a.TicketType not in ('Voucher', 'Others', 'MP MARKER')
  and a.VoucherOnly = 'No'
  and a.ds = '100031'
group by a.order_no
       , a.inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.main_ta_id
       , a.country
       , a.company_name
       , a.ta_id
       , a.offer_name
       , a.rwsreferenceno
       , a.sessiontime
       , a.ValidFrom
       , a.agegroup
       , a.VisitDate
       , a.offer_identifier
       , a.ORDER_SOURCE_CHANNEL
       , a.Golden_ticket_Flag
       , a.commodity_status_time
       , a.eligible
       , a.commission_type
       , a.commission_name
       , a.ds
union all
--Voucher的数据，这里不能合并park
select a.order_no
     , a.inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.comments
     , a.trans_time
     , a.main_ta_id
     , a.country
     , a.company_name
     , a.ta_id
     , a.offer_name
     , a.rwsreferenceno
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , a.agegroup
     , a.VisitDate
     , a.offer_identifier
     , a.ORDER_SOURCE_CHANNEL
     , a.commodity_status_time
     , case
           when a.Golden_ticket_Flag = 'Y'
               then --a.sum_attendance_number
               sum(a.sum_attendance_number) / count(1)
           else sum(a.sum_attendance_number)
    end as sum_attendance_number
     , a.eligible
     , a.commission_type
     , a.commission_name
     , a.ds
from rws_pams_report_prd.dws_Attendance_Incentive_Report_P_tmp2 a
where --( a.VoucherOnly = 'Yes' or  (a.TicketType not in ('Voucher','Others','MP MARKER') and a.VoucherOnly = 'No') )
    a.VoucherOnly = 'Yes'
  and a.ds = '100031'
group by a.order_no
       , a.inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.main_ta_id
       , a.country
       , a.company_name
       , a.ta_id
       , a.offer_name
       , a.rwsreferenceno
       , a.park
       , a.ParkName
       , a.sessiontime
       , a.ValidFrom
       , a.agegroup
       , a.VisitDate
       , a.offer_identifier
       , a.ORDER_SOURCE_CHANNEL
       , a.Golden_ticket_Flag
       , a.commodity_status_time
       , a.eligible
       , a.commission_type
       , a.commission_name
       , a.ds;
-----for report2 end  