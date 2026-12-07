--*****************************************
-- pams_reports_attactions_report_3.4.2
--*****************************************


--单个plu，无pkg plu
drop table if exists rws_pams_report_prd.dws_attactions_expired_report_tmp;
create table if not exists rws_pams_report_prd.dws_attactions_expired_report_tmp
as
select a.order_no as rws_order_no
     , a.channel_name
     , a.ticket_expired_date
     , a.theme_park
     , a.theme_park_name
     , a.plu_code
     , a.plu_description
     , a.ticket_type
     , a.age_group
     , a.quantity
     , a.ticket_price_exc_gst
     , a.gst_amount
     , a.fixed_comm_exc_gst
     , b.trans_channel
     , b.OFFER_IDENTIFIER
     , b.content_value
     , b.offer_no
     , b.offer_qty
     , b.category
     , b.order_no
     --,b.RwsReferenceNo
     , ''         as pkg_plu
     , ''         as pkg_PluDescription
     , b.DICT_NAME_category_name
     , b.trans_type
     , b.main_ta_id
     , '100031'   as ds
from rws_pams_report_prd.dws_gly_bme_report_ticket_expired a
         inner join
     (select plucode
           , VisualId
           , trans_channel
           , OFFER_IDENTIFIER
           , content_value
           , offer_no
           , offer_qty
           , category
           , order_no
           , RwsReferenceNo
           , DICT_NAME_category_name
           , trans_type
           , main_ta_id
      from rws_pams_report_prd.cdm_fct_trans_sub_order_product_di
      where trans_type = 'booking'
        and ds = '100031') b
     on a.order_no = b.RwsReferenceNo
         and a.plu_code = b.plucode
--and     a.vid = b.VisualId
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
--left outer join
--        rws_pams_report_prd.dtp_pams_sit_prod_prod_galaxy_plu_basic d
--on      a.plu_code = d.plu_code
--and     d.ds = '100031'        

where a.ds = '20200624'
  and a.quantity > 0

union all
select a.order_no as rws_order_no
     , a.channel_name
     , a.ticket_expired_date
     , a.theme_park
     , a.theme_park_name
     , a.plu_code
     , a.plu_description
     , a.ticket_type
     , a.age_group
     , a.quantity
     , a.ticket_price_exc_gst
     , a.gst_amount
     , a.fixed_comm_exc_gst
     , b.trans_channel
     , b.OFFER_IDENTIFIER
     , b.content_value
     , b.offer_no
     , b.offer_qty
     , b.category
     , b.order_no
     --,b.RwsReferenceNo
     , ''         as pkg_plu
     , ''         as pkg_PluDescription
     , b.DICT_NAME_category_name
     , b.trans_type
     , b.main_ta_id
     , '100031'   as ds
from rws_pams_report_prd.dws_gly_bme_report_ticket_expired a
         inner join
     (select plucode
           , VisualId
           , trans_channel
           , OFFER_IDENTIFIER
           , content_value
           , offer_no
           , offer_qty
           , category
           , order_no
           , RwsReferenceNo
           , DICT_NAME_category_name
           , trans_type
           , main_ta_id
      from rws_pams_report_prd.cdm_fct_trans_sub_order_product_di
      where trans_type in ('refund', 'revalidation')
        and ds = '100031') b
     on a.order_no = b.RwsReferenceNo
         and a.plu_code = b.plucode
--and     a.vid = b.VisualId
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
--left outer join
--        rws_pams_report_prd.dtp_pams_sit_prod_prod_galaxy_plu_basic d
--on      a.plu_code = d.plu_code
--and     d.ds = '100031'   \t        

where a.ds = '20200624'
  and a.quantity < 0;


--pkg plu, 
drop table if exists rws_pams_report_prd.dws_attactions_expired_report_tmp2;
create table if not exists rws_pams_report_prd.dws_attactions_expired_report_tmp2
as
select a.order_no       as rws_order_no
     , a.channel_name
     , a.ticket_expired_date
     , a.theme_park
     , a.theme_park_name
     , a.plu_code
     , a.plu_description
     , a.ticket_type
     , a.age_group
     , a.quantity
     , a.ticket_price_exc_gst
     , a.gst_amount
     , a.fixed_comm_exc_gst
     , b.trans_channel
     , b.OFFER_IDENTIFIER
     , b.content_value
     , b.offer_no
     , b.offer_qty
     , b.category
     , b.order_no
     --,b.RwsReferenceNo
     , b.plucode        as pkg_plu
     , b.PluDescription as pkg_PluDescription
     , b.DICT_NAME_category_name
     , b.trans_type
     , b.main_ta_id
     , '100031'         as ds
from rws_pams_report_prd.dws_gly_bme_report_ticket_expired a
         inner join
     (select plucode
           , VisualId
           , PackageSpec
           , PluDescription
           , trans_channel
           , OFFER_IDENTIFIER
           , content_value
           , offer_no
           , offer_qty
           , category
           , order_no
           , RwsReferenceNo
           , DICT_NAME_category_name
           , trans_type
           , main_ta_id
      from rws_pams_report_prd.cdm_fct_trans_sub_order_product_di
      where trans_type = 'booking'
        and ds = '100031') b
     on a.order_no = b.RwsReferenceNo
         and b.PackageSpec like '%' || a.plu_code || '%'
--and     b.PackageSpec like '%'||a.vid||'%'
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
--left outer join
--        rws_pams_report_prd.dtp_pams_sit_prod_prod_galaxy_plu_basic d
--on      a.plu_code = d.plu_code
--and     d.ds = '100031'        

where a.ds = '20200624'
  and a.quantity > 0

union all
select a.order_no       as rws_order_no
     , a.channel_name
     , a.ticket_expired_date
     , a.theme_park
     , a.theme_park_name
     , a.plu_code
     , a.plu_description
     , a.ticket_type
     , a.age_group
     , a.quantity
     , a.ticket_price_exc_gst
     , a.gst_amount
     , a.fixed_comm_exc_gst
     , b.trans_channel
     , b.OFFER_IDENTIFIER
     , b.content_value
     , b.offer_no
     , b.offer_qty
     , b.category
     , b.order_no
     --,b.RwsReferenceNo
     , b.plucode        as pkg_plu
     , b.PluDescription as pkg_PluDescription
     , b.DICT_NAME_category_name
     , b.trans_type
     , b.main_ta_id
     , '100031'         as ds
from rws_pams_report_prd.dws_gly_bme_report_ticket_expired a
         inner join
     (select plucode
           , VisualId
           , PackageSpec
           , PluDescription
           , trans_channel
           , OFFER_IDENTIFIER
           , content_value
           , offer_no
           , offer_qty
           , category
           , order_no
           , RwsReferenceNo
           , DICT_NAME_category_name
           , trans_type
           , main_ta_id
      from rws_pams_report_prd.cdm_fct_trans_sub_order_product_di
      where trans_type in ('refund', 'revalidation')
        and ds = '100031') b
     on a.order_no = b.RwsReferenceNo
         and b.PackageSpec like '%' || a.plu_code || '%'
--and     b.PackageSpec like '%'||a.vid||'%'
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
--left outer join
--        rws_pams_report_prd.dtp_pams_sit_prod_prod_galaxy_plu_basic d
--on      a.plu_code = d.plu_code
--and     d.ds = '100031'   \t        

where a.ds = '20200624'
  and a.quantity < 0;

--temp3, 合并temp 1,2
drop table if exists rws_pams_report_prd.dws_attactions_expired_report_tmp3;
create table if not exists rws_pams_report_prd.dws_attactions_expired_report_tmp3
as
select a.*
from rws_pams_report_prd.dws_attactions_expired_report_tmp a
where a.ds = '100031'
union all
select a.*
from rws_pams_report_prd.dws_attactions_expired_report_tmp2 a
where a.ds = '100031';

--temp4, group by order_no,offer_no
drop table if exists rws_pams_report_prd.dws_attactions_expired_report_tmp4;
create table if not exists rws_pams_report_prd.dws_attactions_expired_report_tmp4
as
select a.order_no
     , a.offer_no
     , sum(offer_qty) as sum_offer_qty
     , a.ds
from rws_pams_report_prd.dws_attactions_expired_report_tmp3 a

where a.ds = '100031'
group by a.order_no
       , a.offer_no
       , a.ds;

--report11
-- insert overwrite table rws_pams_report_prd.dws_Attraction_Transaction_Report partition (ds)
-- select  a.trans_channel as source
--         ,a.channel_name as sales_channel
--         ,a.transaction_date as transaction_date
--         ,to_char(to_date(a.transaction_date,'yyyy-mm-dd hh:mi:ss'),'yyyymm') as transaction_month
--         ,a.category as category_type
--         ,a.DICT_NAME_category_name as category_name
--         ,a.customer_group as customer_group
--         ,a.DICT_NAME_customer_group_name as customer_group_name
--         ,a.company_name as customer_name
--         ,a.ta_id as pams_customer_id
--         ,a.peoplesoft_ar_account_id as people_soft_customer_id
--         ,a.theme_park as theme_park
--         ,a.plu_code
--         ,a.plu_description
--         ,a.offer_code
--         ,a.offer_description
--         ,a.ticket_type
--         ,a.age_group
--         ,a.order_no as pams_order_no
--         ,a.order_no as galaxy_order_no
--         ,a.ta_reference_no
--         ,a.payment_mode as payment_type
--         ,a.price_inc_gst as ticket_price_inc_gst
--         ,a.price_exc_gst as ticket_price_exc_gst
--         ,a.gst_amount
--         ,a.gst as gst_rate
--         ,a.commission_fee_amount + a.commission_tax_amount as fixed_comm_inc_gst
--         ,a.commission_fee_amount as fixed_comm_exc_gst
--         ,a.vid as ticket_vid
--         ,a.quantity
--         ,a.ticket_end_date
--         ,a.SessionTime as show_time
--         ,a.ticket_usage_date as ticket_usage
--         ,a.trans_type as transaction_type
--         ,a.main_ta_id
--         ,getdate() as create_time
--         ,getdate() as update_time
--         ,a.pkg_plu as package_plu_code
--         ,a.pkg_PluDescription as package_plu_description
--         ,a.card_type as settlement_type
--         ,a.transaction_status
--         ,decode(a.trans_status,'Complete','Confirmed',a.trans_status) as order_status
--         ,a.ticket_start_date
--         ,case when a.trans_type in ('refund', 'revalidation')
--                 then -1
--               when a.trans_type = 'booking'
--                 then 1
--               else 1
--               end
--         * b.sum_fee_net_amount as offer_price
--         ,a.theme_park_name        
--         ,a.ds     
-- from    rws_pams_report_prd.dws_attactions_report_tmp4 a
-- left outer join
--         rws_pams_report_prd.dws_attactions_report_tmp5 b
-- on      a.order_no = b.order_no
-- and     a.offer_code = b.offer_code
-- and     b.ds = '100031'

-- where   a.ds = '100031';     


--report12
insert
overwrite table rws_pams_report_prd.dws_Attraction_Expired_Report partition (ds)
select a.trans_channel                     as source
     , a.channel_name                      as sales_channel
     , NULLIF(a.ticket_expired_date, '')   as expired_date
     , substr(a.ticket_expired_date, 1, 6) as expired_month
     , a.theme_park
     , a.plu_code
     , a.plu_description
     , a.OFFER_IDENTIFIER                  as offer_code
     , a.content_value                     as offer_description
     , a.ticket_type
     , a.age_group
     , a.category                          as category_type
     , a.DICT_NAME_category_name           as category_name
     , a.order_no                          as pams_order_no
     , a.rws_order_no                      as galaxy_order_no
     , case
           when a.trans_type in ('refund', 'revalidation')
               then -1
           when a.trans_type = 'booking'
               then 1
           else 1
           end
    * b.sum_offer_qty                      as quantity_sold
     , a.quantity                          as quantity_expired
     , a.ticket_price_exc_gst
     , a.gst_amount                        as unit_gst
     , a.ticket_price_exc_gst * a.quantity as amount_exc_gst
     , a.fixed_comm_exc_gst / a.quantity   as unit_fixed_comm_exc_gst
     , a.fixed_comm_exc_gst                as total_fixed_comm_exc_gst
     , a.trans_type                        as transaction_type
     , a.main_ta_id
     , getdate()                           as create_time
     , getdate()                           as update_time
     , a.theme_park_name
     , concat(f.gst_rate, '%')                gst_rate
     , a.ds
from rws_pams_report_prd.dws_attactions_expired_report_tmp3 a
         left outer join
     rws_pams_report_prd.dws_attactions_expired_report_tmp4 b
     on a.order_no = b.order_no
         and a.offer_no = b.offer_no
         and b.ds = '100031'
         left join (select order_No, max(gst_rate) gst_rate, ds
                    from rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp
                    group by order_No, ds) f
                   on a.order_No = f.order_NO

where a.ds = '100031';



--report13
-- insert overwrite table rws_pams_report_prd.dws_Attraction_Attendance_Report partition (ds)
-- select  a.trans_channel as source
--         ,a.channel_name as sales_channel
--         ,a.ticket_usge_date
--         ,substr(a.ticket_usge_date,1,6) as ticket_usage_month
--         ,a.theme_park
--         ,a.plu_code
--         ,a.plu_description    
--         ,a.offer_code
--         ,a.offer_description
--         ,a.ticket_type
--         ,a.age_group
--         ,a.category_type
--         ,'' as category_name
--         ,a.unique_count as quantity
--         ,a.unit_price as ticket_price_exc_gst
--         ,a.gst_amount as unit_gst
--         ,a.unit_price * unique_count as amount_exc_gst
--         ,a.fxed_comm_exc_gst as unit_fixed_comm_exc_gst
--         ,a.fxed_comm_exc_gst * unique_count as total_fixed_comm_exc_gst
--         ,a.main_ta_id
--         ,getdate() as create_time
--         ,getdate() as update_time
--         ,a.package_plu as package_plu_code
--         ,b.plu_desc as package_plu_description
--         ,a.coa
--         ,a.admission as day_admission
--         ,a.ds
-- from    rws_pams_report_prd.dws_gly_bme_report_ticket_attendance a
-- left outer join
--         rws_pams_report_prd.dtp_pams_sit_prod_prod_galaxy_plu_basic b
-- on      a.package_plu = b.plu_code
-- and     b.ds = '100031'  

-- where   a.ds = '';