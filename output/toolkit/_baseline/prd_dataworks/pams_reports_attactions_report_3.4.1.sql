--*****************************************
-- pams_reports_attactions_report_3.4.1
--*****************************************


--已有的报表rws_pams_report_prd.dws_gly_bme_report_transaction是item plu级别的数据，包括单plu和pkg的item plu
--而rws_pams_report_prd.cdm_fct_trans_sub_order_product_di是单plu 和 pkg plu的数据，没有pkg的item plu的数据
--所以这样直接关联会缺失pkg的item plu的数据

--temp table 1
drop table if exists rws_pams_report_prd.dws_attactions_report_tmp;
create table if not exists rws_pams_report_prd.dws_attactions_report_tmp
as
select a.order_no
     , a.VisualId
     , substr(a.inure_time, 1, 10)                                                  as inure_time
     , a.trans_type
     , a.trans_channel
     , a.trans_status
     , a.trans_time
     , a.trans_fee
     , a.payment_mode
     , a.trans_order_customer_ta_id
     , a.ta_name
     , a.main_ta_id
     , a.country_code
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
     , a.sessiontime
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
     , a.TicketType
     , a.PackageSpec
     , a.offer_identifier
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
     , a.transaction_id
     , a.account_book_type
     , a.account_book_id
     , a.ta_reference_no
     , a.filename
     , a.gst_reg_no
     , a.fee_net_amount
     , a.tax_amount
     , a.tax_rate
     , a.offer_qty
     , a.content_value
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.commission_type
     , b.commission_status
     , b.commission_status_time
     , a.ds
from rws_pams_report_prd.cdm_fct_trans_sub_order_product_di a
         inner join
     (select order_no
           , commodity_inst_id
           , commodity_spec_id
           , commission_type
           , commission_status
           , commission_status_time
           , commission_fee_amount
           , commission_tax_amount
      from rws_pams_report_prd.cdm_fct_agent_commission_fee_commodity_di
      where commission_type in ('Fixed', 'Tiered')
        and commission_status in ('Fixed_Complete', 'Tiered_Complete')
        and ds = '100031') b
     on a.order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id

where a.ds = '100031';

--table 2，类似与cmd的fct表。景点交易信息，基于已有的报表rws_pams_report_prd.dws_gly_bme_report_transaction
-- drop table if exists rws_pams_report_prd.dws_attactions_report_tmp2;
-- create table if not exists rws_pams_report_prd.dws_attactions_report_tmp2
-- as
-- select  a.channel_name
--         ,a.transaction_date
--         ,a.theme_park
--         ,a.plu_code
--         ,a.plu_description
--         ,a.offer_code
--         ,a.offer_description
--         ,a.price_inc_gst
--         ,a.price_exc_gst
--         ,a.gst_amount
--         ,a.vid
--         ,a.quantity
--         ,a.ticket_start_date
--         ,a.ticket_end_date
--         ,a.ticket_usage_date
--         ,b.trans_channel
--         ,b.RwsReferenceNo
--         ,b.category
--         ,b.customer_group
--         ,b.company_name
--         ,b.ta_id
--         ,b.peoplesoft_ar_account_id
--         --,b.
--         -- b.
--         ,b.TicketType
--         ,b.agegroup
--         ,b.DICT_NAME_category_name
--         ,b.DICT_NAME_customer_group_name        
--         ,b.order_no
--         ,b.ta_reference_no
--         ,b.payment_mode
--         ,b.trans_status
--         ,case when b.trans_status in ('Complete', 'Void', 'Cancelled')
--                 then 'Successful'
--               else 'Unsuccessful'
--               end as Transaction_Status
--         ,b.tax_rate
--         ,b.commission_fee_amount
--         ,b.commission_tax_amount
--         ,b.sessiontime
--         ,b.trans_type
--         ,b.main_ta_id
--         ,c.card_type
--         ,'100031' as ds
-- from    rws_pams_report_prd.dws_gly_bme_report_transaction a
-- left outer join
-- --inner join
--         rws_pams_report_prd.dws_attactions_report_tmp b
-- -- on      a.order_no = b.order_no
-- -- and     a.vid = b.VisualId
-- on      a.order_no = b.RwsReferenceNo
-- and     a.plu_code = b.plucode
-- and     a.vid = b.VisualId
-- and     b.ds = '100031'
-- left outer join
--         (
--             select  
--                 distinct
--                     a.external_order_no
--                     ,c.card_type
--             from    rws_pams_report_prd.DTP_PAMS_PAYMT_PAYMENT_order a
--             inner join
--                     rws_pams_report_prd.DTP_PAMS_PAYMT_PAYMENT_sub_order b
--             on      a.id = b.payment_order_id
--             and     b.ds = '100031'
--             inner join
--                     rws_pams_report_prd.DTP_PAMS_PAYMT_PAYMENT_gateway_config c
--             on      b.payment_gateway_id = c.id
--             and     c.ds = '100031'

--             where   a.ds = '100031'
--         ) c
-- on      a.order_no = c.external_order_no	        

-- where   a.ds = '20200624';

--单个plu，无pkg plu
drop table if exists rws_pams_report_prd.dws_attactions_report_tmp2;
create table if not exists rws_pams_report_prd.dws_attactions_report_tmp2
as
select a.channel_name
     , a.transaction_date
     , a.theme_park
     , a.theme_park_name
     , a.plu_code
     , a.plu_description
     , a.offer_code
     , a.offer_description
     , a.price_inc_gst
     , a.price_exc_gst
     , a.gst_amount
     , a.vid
     , a.quantity
     , a.ticket_start_date
     , a.ticket_end_date
     , a.ticket_usage_date
     , b.trans_channel
     , b.RwsReferenceNo
     , b.category
     , b.customer_group
     , b.company_name
     , b.ta_id
     , b.peoplesoft_ar_account_id
     , ''       as pkg_plu
     , ''       as pkg_PluDescription
     , d.ticket_type
     , d.age_group
     , b.DICT_NAME_category_name
     , b.DICT_NAME_customer_group_name
     , b.order_no
     , b.ta_reference_no
     , b.payment_mode
     , b.trans_status
     , case
           when b.trans_status in ('Complete', 'Void', 'Cancelled')
               then 'Successful'
           else 'Unsuccessful'
    end         as Transaction_Status
     , d.gst
     , b.fee_net_amount
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.sessiontime
     , b.trans_type
     , b.main_ta_id
     , c.card_type
     , '100031' as ds
from rws_pams_report_prd.dws_gly_bme_report_transaction a
         inner join
     (select RwsReferenceNo
           , plucode
           , VisualId
           , trans_channel
           , category
           , customer_group
           , company_name
           , ta_id
           , peoplesoft_ar_account_id
           , DICT_NAME_category_name
           , DICT_NAME_customer_group_name
           , order_no
           , ta_reference_no
           , payment_mode
           , trans_status
           , fee_net_amount
           , commission_fee_amount
           , commission_tax_amount
           , sessiontime
           , trans_type
           , main_ta_id
      from rws_pams_report_prd.dws_attactions_report_tmp
      where trans_type = 'booking'
        and ds = '100031') b
     on a.order_no = b.RwsReferenceNo
         and a.plu_code = b.plucode
         and a.vid = b.VisualId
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

      where a.ds = '100031') c
     on a.order_no = c.external_order_no
         left outer join
     rws_pams_report_prd.DTP_PAMS_PROD_PROD_galaxy_plu_basic d
     on a.plu_code = d.plu_code
         and d.ds = '100031'

where a.ds = '20200624'
  and a.quantity > 0

union all
select a.channel_name
     , a.transaction_date
     , a.theme_park
     , a.theme_park_name
     , a.plu_code
     , a.plu_description
     , a.offer_code
     , a.offer_description
     , a.price_inc_gst
     , a.price_exc_gst
     , a.gst_amount
     , a.vid
     , a.quantity
     , a.ticket_start_date
     , a.ticket_end_date
     , a.ticket_usage_date
     , b.trans_channel
     , b.RwsReferenceNo
     , b.category
     , b.customer_group
     , b.company_name
     , b.ta_id
     , b.peoplesoft_ar_account_id
     , ''       as pkg_plu
     , ''       as pkg_PluDescription
     , d.ticket_type
     , d.age_group
     , b.DICT_NAME_category_name
     , b.DICT_NAME_customer_group_name
     , b.order_no
     , b.ta_reference_no
     , b.payment_mode
     , b.trans_status
     , case
           when b.trans_status in ('Complete', 'Void', 'Cancelled')
               then 'Successful'
           else 'Unsuccessful'
    end         as Transaction_Status
     , d.gst
     , b.fee_net_amount
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.sessiontime
     , b.trans_type
     , b.main_ta_id
     , c.card_type
     , '100031' as ds
from rws_pams_report_prd.dws_gly_bme_report_transaction a
         inner join
     (select RwsReferenceNo
           , plucode
           , VisualId
           , trans_channel
           , category
           , customer_group
           , company_name
           , ta_id
           , peoplesoft_ar_account_id
           , DICT_NAME_category_name
           , DICT_NAME_customer_group_name
           , order_no
           , ta_reference_no
           , payment_mode
           , trans_status
           , fee_net_amount
           , commission_fee_amount
           , commission_tax_amount
           , sessiontime
           , trans_type
           , main_ta_id
      from rws_pams_report_prd.dws_attactions_report_tmp
      where trans_type in ('refund', 'revalidation')
        and ds = '100031') b
     on a.order_no = b.RwsReferenceNo
         and a.plu_code = b.plucode
         and a.vid = b.VisualId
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

      where a.ds = '100031') c
     on a.order_no = c.external_order_no
         left outer join
     rws_pams_report_prd.DTP_PAMS_PROD_PROD_galaxy_plu_basic d
     on a.plu_code = d.plu_code
         and d.ds = '100031'

where a.ds = '20200624'
  and a.quantity < 0;


--pkg plu, 
drop table if exists rws_pams_report_prd.dws_attactions_report_tmp3;
create table if not exists rws_pams_report_prd.dws_attactions_report_tmp3
as
select a.channel_name
     , a.transaction_date
     , a.theme_park
     , a.theme_park_name
     , a.plu_code
     , a.plu_description
     , a.offer_code
     , a.offer_description
     , a.price_inc_gst
     , a.price_exc_gst
     , a.gst_amount
     , a.vid
     , a.quantity
     , a.ticket_start_date
     , a.ticket_end_date
     , a.ticket_usage_date
     , b.trans_channel
     , b.RwsReferenceNo
     , b.category
     , b.customer_group
     , b.company_name
     , b.ta_id
     , b.peoplesoft_ar_account_id
     , b.plucode        as pkg_plu
     , b.PluDescription as pkg_PluDescription
     , d.ticket_type
     , d.age_group
     , b.DICT_NAME_category_name
     , b.DICT_NAME_customer_group_name
     , b.order_no
     , b.ta_reference_no
     , b.payment_mode
     , b.trans_status
     , case
           when b.trans_status in ('Complete', 'Void', 'Cancelled')
               then 'Successful'
           else 'Unsuccessful'
    end                 as Transaction_Status
     , d.gst
     , b.fee_net_amount
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.sessiontime
     , b.trans_type
     , b.main_ta_id
     , c.card_type
     , '100031'         as ds
from rws_pams_report_prd.dws_gly_bme_report_transaction a
         inner join
     (select RwsReferenceNo
           , plucode
           , PackageSpec
           , PluDescription
           , VisualId
           , trans_channel
           , category
           , customer_group
           , company_name
           , ta_id
           , peoplesoft_ar_account_id
           , DICT_NAME_category_name
           , DICT_NAME_customer_group_name
           , order_no
           , ta_reference_no
           , payment_mode
           , trans_status
           , fee_net_amount
           , commission_fee_amount
           , commission_tax_amount
           , sessiontime
           , trans_type
           , main_ta_id
      from rws_pams_report_prd.dws_attactions_report_tmp
      where trans_type = 'booking'
        and ds = '100031') b
     on a.order_no = b.RwsReferenceNo
         and b.PackageSpec like '%' || a.plu_code || '%'
         and b.PackageSpec like '%' || a.vid || '%'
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

      where a.ds = '100031') c
     on a.order_no = c.external_order_no
         left outer join
     rws_pams_report_prd.DTP_PAMS_PROD_PROD_galaxy_plu_basic d
     on a.plu_code = d.plu_code
         and d.ds = '100031'

where a.ds = '20200624'
  and a.quantity > 0

union all
select a.channel_name
     , a.transaction_date
     , a.theme_park
     , a.theme_park_name
     , a.plu_code
     , a.plu_description
     , a.offer_code
     , a.offer_description
     , a.price_inc_gst
     , a.price_exc_gst
     , a.gst_amount
     , a.vid
     , a.quantity
     , a.ticket_start_date
     , a.ticket_end_date
     , a.ticket_usage_date
     , b.trans_channel
     , b.RwsReferenceNo
     , b.category
     , b.customer_group
     , b.company_name
     , b.ta_id
     , b.peoplesoft_ar_account_id
     , b.plucode        as pkg_plu
     , b.PluDescription as pkg_PluDescription
     , d.ticket_type
     , d.age_group
     , b.DICT_NAME_category_name
     , b.DICT_NAME_customer_group_name
     , b.order_no
     , b.ta_reference_no
     , b.payment_mode
     , b.trans_status
     , case
           when b.trans_status in ('Complete', 'Void', 'Cancelled')
               then 'Successful'
           else 'Unsuccessful'
    end                 as Transaction_Status
     , d.gst
     , b.fee_net_amount
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.sessiontime
     , b.trans_type
     , b.main_ta_id
     , c.card_type
     , '100031'         as ds
from rws_pams_report_prd.dws_gly_bme_report_transaction a
         inner join
     (select RwsReferenceNo
           , plucode
           , PackageSpec
           , PluDescription
           , VisualId
           , trans_channel
           , category
           , customer_group
           , company_name
           , ta_id
           , peoplesoft_ar_account_id
           , DICT_NAME_category_name
           , DICT_NAME_customer_group_name
           , order_no
           , ta_reference_no
           , payment_mode
           , trans_status
           , fee_net_amount
           , commission_fee_amount
           , commission_tax_amount
           , sessiontime
           , trans_type
           , main_ta_id
      from rws_pams_report_prd.dws_attactions_report_tmp
      where trans_type in ('refund', 'revalidation')
        and ds = '100031') b
     on a.order_no = b.RwsReferenceNo
         and b.PackageSpec like '%' || a.plu_code || '%'
         and b.PackageSpec like '%' || a.vid || '%'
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

      where a.ds = '100031') c
     on a.order_no = c.external_order_no
         left outer join
     rws_pams_report_prd.DTP_PAMS_PROD_PROD_galaxy_plu_basic d
     on a.plu_code = d.plu_code
         and d.ds = '100031'

where a.ds = '20200624'
  and a.quantity < 0;

--temp4, 合并temp 2,3
drop table if exists rws_pams_report_prd.dws_attactions_report_tmp4;
create table if not exists rws_pams_report_prd.dws_attactions_report_tmp4
as
select a.*
from rws_pams_report_prd.dws_attactions_report_tmp2 a
where a.ds = '100031'
union all
select a.*
from rws_pams_report_prd.dws_attactions_report_tmp3 a
where a.ds = '100031';

--temp5, group by order_no,offer_no
drop table if exists rws_pams_report_prd.dws_attactions_report_tmp5;
create table if not exists rws_pams_report_prd.dws_attactions_report_tmp5
as
select a.order_no
     , a.offer_code
     , sum(a.fee_net_amount) as sum_fee_net_amount
     , a.ds
from rws_pams_report_prd.dws_attactions_report_tmp4 a

where a.ds = '100031'
group by a.order_no
       , a.offer_code
       , a.ds;

--for report 12 , AttractionExpiredReport
--temp table 1
-- drop table if exists rws_pams_report_prd.dws_attactions_expired_report_tmp;
-- create table if not exists rws_pams_report_prd.dws_attactions_expired_report_tmp
-- as
-- select  a.channel_name
--         ,a.ticket_expired_date
--         ,a.theme_park
--         ,a.plu_code
--         ,a.plu_description
--         --
--         ,a.ticket_type
--         ,a.age_group
--         ,a.quantity
--         ,a.ticket_price_exc_gst
--         ,a.gst_amount
--         ,a.fixed_comm_exc_gst
--         ,b.trans_channel
--         ,b.OFFER_IDENTIFIER
--         ,b.content_value
--         ,b.category
--         ,b.order_no
--         ,b.RwsReferenceNo
--         ,b.DICT_NAME_category_name
--         ,b.trans_type
--         ,b.main_ta_id
--         ,'100031' as ds
-- from    rws_pams_report_prd.dws_gly_bme_report_ticket_expired a
-- left outer join
-- --inner join
--         rws_pams_report_prd.cdm_fct_trans_sub_order_product_di b
-- -- on      a.order_no = b.order_no
-- -- and     a.vid = b.VisualId
-- on      a.order_no = b.RwsReferenceNo
-- and     a.plu_code = b.plucode
-- --and     a.vid = b.VisualId
-- and     b.ds = '100031'      

-- where   a.ds = '20200624';

