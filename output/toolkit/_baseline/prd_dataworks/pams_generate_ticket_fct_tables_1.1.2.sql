--*****************************************
-- pams_generate_ticket_fct_tables_1.1.2
--*****************************************

--upd 2021-01-17 可能由于dataphin版本变更，代码文件突然不能保存和执行，所以将1.1 拆分成1.1.1和1.1.2
--*****************************************


drop table if exists rws_pams_report_prd.fct_trans_sub_order_product_tmp2;
create table if not exists rws_pams_report_prd.fct_trans_sub_order_product_tmp2
as
select a.order_no
     , a.vidrefundgroup
     --,sum(a.product_basic_price*10)/10 as offer_price
     , sum(cast(a.product_basic_price as DECIMAL) * 10 / 10) as offer_price
     , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_tmp a

where a.ds = '100031'
group by a.order_no
       , a.vidrefundgroup
       , a.ds;

drop table if exists rws_pams_report_prd.fct_trans_sub_order_product_di;
create table if not exists rws_pams_report_prd.fct_trans_sub_order_product_di
as
select a.*
     , case
           when a.attractiongrouptype = 'Fixed' -- Fixed场景，booking, refund, revalidation 都可直接取到，plu x n 也一样
               then a.offer_basic_price
           when a.attractiongrouptype in ('Multiple', 'Single') -- Multiple场景，门票的情况
               and (a.NumOfPaxReal is null or a.NumOfPaxReal = '0')
               and a.tickettype <> 'Voucher'
               then b.offer_price
           when a.attractiongrouptype in ('Multiple', 'Single') -- Multiple场景，Voucher的情况
               and (a.NumOfPaxReal is null or a.NumOfPaxReal = '0')
               and a.tickettype = 'Voucher'
               then a.product_basic_price
           when a.NumOfPaxReal is not null and a.NumOfPaxReal > 0 -- GT票
               then a.product_basic_price
           else a.product_basic_price
    end as offer_price
from rws_pams_report_prd.fct_trans_sub_order_product_tmp a
         left join
     rws_pams_report_prd.fct_trans_sub_order_product_tmp2 b
     on a.order_no = b.order_no
         and a.vidrefundgroup = b.vidrefundgroup
         and b.ds = '100031'

where a.ds = '100031';

--cdm table2 佣金记录信息,agent_commission_fee_commodity为主表，由于该表中存在PKG PLU和item plu，所以关联到订单-产品表之后，只会显示pkg plu的数据和单个plu的数据，不会显示item plu的数据，整体数据会变少。
drop table if exists rws_pams_report_prd.fct_agent_commission_fee_commodity_di;
create table if not exists rws_pams_report_prd.fct_agent_commission_fee_commodity_di
as
select a.fee_id
     , a.order_no
     , a.commodity_inst_id
     , a.commodity_spec_id
     , a.commission_fee_amount                       -- 总佣金，含税（税率0或者7%）
     -- ,round
     --  (
     --     case when g.gst_reg_no is null or g.gst_reg_no = '' --税率0或者7%
     --             then 0
     --         else h.attr_value
     --         end
     --     / (1 + h.attr_value)
     --     * a.commission_fee_amount
     --   ,2
     --  ) as commission_tax_amount
     , a.commission_gst_amount commission_tax_amount --后续业务侧新加的字段
     , case
           when c.commodity_status = 'Isuse'
               then c.attendance_number
           else 0
    end             as         attendance_number
     , b.status
     , b.commission_type
     , b.commission_status
     , b.commission_status_time
     , c.commodity_status
     , c.commodity_status_time
     , d.attr_value as         FixedGstSpeedTypeKey
     , e.attr_value as         FixedSpeedTypeKey
     , a.ds
from rws_pams_report_prd.dtp_pams_agent_agent_commission_fee_commodity a
         inner join
     rws_pams_report_prd.dtp_pams_agent_agent_commission_fee b
--on      a.order_no = b.order_no
     on a.fee_id = b.fee_id
         and b.ds = '100031'
         inner join
     rws_pams_report_prd.dtp_pams_agent_agent_commission_order_commodity c
     on a.order_no = c.order_no
         and a.commodity_inst_id = c.commodity_inst_id
         and c.ds = '100031'
         left outer join
     (select order_commodity_id
           , attr_value
      from rws_pams_report_prd.dtp_pams_agent_agent_commission_order_commodity_attribute
      where attr_name = 'FixedGstSpeedTypeKey'
        and ds = '100031') d
     on c.order_commodity_id = d.order_commodity_id
         left outer join
     (select order_commodity_id
           , attr_value
      from rws_pams_report_prd.dtp_pams_agent_agent_commission_order_commodity_attribute
      where attr_name = 'FixedSpeedTypeKey'
        and ds = '100031') e
     on c.order_commodity_id = e.order_commodity_id
         left outer join
     (select distinct order_no
                    , ta_id
                    , ta_name
                    , main_ta_id
                    , main_ta_name
                    , country_code
      from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_order_customer
      where sub_order_product_id = 0
        and ds = '100031') f
     on a.order_no = f.order_no
         left outer join
     rws_pams_report_prd.dtp_pams_agent_agent_ta_company_info g
     on f.main_ta_id = g.ta_id
         and g.ds = '100031'
-- where   a.commission_type= 'Fixed'
-- and     a.commission_status = 'Fixed_Complete'
-- and     a.ds = '100031'
where a.ds = '100031';

--order_offerorder_offer
drop table if exists rws_pams_report_prd.fct_trans_order_offer_di;
create table if not exists rws_pams_report_prd.fct_trans_order_offer_di
as
select a.order_no
     , a.offer_id
     , a.offer_no
     , a.offer_qty
     , a.offer_basic_price
     , b.spec_value as AttractionGroupType
     , c.spec_value as NumOfPax
     , a.ds
from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_order_offer a
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_order_offer_spec
      where spec_name = 'AttractionGroupType'
        and ds = '100031') b
     on a.order_no = b.order_no
         and a.offer_id = b.offer_id
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_order_offer_spec
      where spec_name = 'NumOfPax'
        and ds = '100031') c
     on a.order_no = c.order_no
         and a.offer_id = c.offer_id

where a.ds = '100031';


drop table if exists rws_pams_report_prd.fct_trans_sub_order_product_fee_di;
create table if not exists rws_pams_report_prd.fct_trans_sub_order_product_fee_di
as
select order_no
     , sub_order_prod_id
     , offer_id
     , tax_rate
     , fee_net_amount
     , tax_amount
     , ds
from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_sub_order_product_fee
where ds = '100031';

----增加BOCA Fee作为报表的记录
drop table if exists rws_pams_report_prd.dws_boca_fee_tmp;
create table if not exists rws_pams_report_prd.dws_boca_fee_tmp
as
select distinct a.order_no
              , a.offer_id
              , a.offer_no
              , a.delivery_mode
              , a.reference_no
              , a.country
              , a.coba_plu
              , a.delivery_unit_amount
              , a.delivery_count
              , a.delivery_total_amount
              , a.ORDER_SOURCE_CHANNEL
              , a.partnersInvoiceNo
              , a.trans_time
              , a.trans_channel
              , a.offer_name
              , a.category
              , a.DICT_NAME_category_name
              , a.customer_group
              , a.dict_name_customer_group_name
              , a.company_name
              , a.account_book_type
              , a.agent_ta_mapping_ta_id
              , a.galaxy_customer_id
              , a.ta_id
              , a.ta_name
              , a.comments
              , a.rwsreferenceno
              , a.trans_order_customer_ta_id
              , case
                    when a.gst_reg_no is null or a.gst_reg_no = ''
                        then 'N'
                    else 'Y'
    end as gst_indicator
              , case
                    when a.category in ('10', '30', '20')
                        then 'Y'
                    else 'N'
    end    commissionable_TA
              , a.trans_type
              , a.trans_status
              , a.fee_id
              , a.payment_mode
              , a.payment_time
              , a.account_book_id
              , a.peoplesoft_ar_account_id
              , a.peoplesoft_ewallet_id
              , a.sales_person
              , a.market
              , a.DICT_NAME_ta_market_name
              , c.card_type
              , a.payment_reference_id
              , a.main_ta_id
              , a.fixed_com_flag
              , a.commission_flag
              , case
                    when b.plu_desc is null
                        then b_vgs.plu_desc
                    else b.plu_desc
    end as plu_desc
              , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_di a
         left outer join
     rws_pams_report_prd.DTP_PAMS_PROD_PROD_galaxy_plu_basic b
     on a.coba_plu = b.plu_code
         and b.ds = '100031'
         left outer join
     dtp_pams_prod_ticket_product_detail b_vgs
     on a.coba_plu = b_vgs.plu_code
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

where a.delivery_mode = 'BOCA'
  and a.ds = '100031';


----增加BOCA Fee作为报表的记录
drop table if exists rws_pams_report_prd.dws_boca_fee_tmp2;
create table if not exists rws_pams_report_prd.dws_boca_fee_tmp2
as
select a.order_no
     , a.offer_id
     , sum(delivery_count)        as sum_order_delivery_count
     , sum(delivery_total_amount) as sum_order_delivery_total_amount
     , a.ds
from rws_pams_report_prd.dws_boca_fee_tmp a
where a.ds = '100031'
group by a.order_no
       , a.offer_id
       , a.ds;


--temp 计算 offer qty
--基于di表，根据开发给的规则计算不同场景的offer_qty
--Fixed 场景；Multiple/Single 场景；团体票场景
drop table if exists rws_pams_report_prd.dws_calculate_offer_qty_price_tmp;
create table if not exists rws_pams_report_prd.dws_calculate_offer_qty_price_tmp
as
--case 1: Fixed 场景
select t.order_no,
       t.offer_no,
       sum(t.calcu_offer_qty) as calcu_offer_qty,
       t.offer_basic_price    as calcu_offer_unit_price,
       t.ds
from (select a.order_no,
             a.offer_no,
             a.calcu_offer_qty,
             b.offer_basic_price,
             a.ds
      from (select a.order_no,
                   a.offer_no,
                   sum(a.offer_qty) as calcu_offer_qty,
                   a.ds
            from rws_pams_report_prd.fct_trans_order_offer_di a
            where AttractionGroupType = 'Fixed'
              and NumOfPax is null
              and ds = '100031'
            group by a.order_no,
                     a.offer_no,
                     a.ds) a
               inner join (select distinct a.order_no,
                                           a.offer_no,
                                           a.offer_basic_price
                           from rws_pams_report_prd.fct_trans_order_offer_di a
                           where AttractionGroupType = 'Fixed'
                             and NumOfPax is null
                             and ds = '100031') b on a.order_no = b.order_no
          and a.offer_no = b.offer_no) t
group by t.order_no,
         t.offer_no,
         t.offer_basic_price,
         t.ds;



drop table if exists rws_pams_report_prd.dws_calculate_offer_qty_price_tmp2;
create table if not exists rws_pams_report_prd.dws_calculate_offer_qty_price_tmp2
as
--case 2: Multiple/Single 场景
select a.order_no
     , a.offer_no
     , a.plucode
     , a.offer_price
     , a.validfrom
     , sum(a.product_qty) / a.Quantity as calcu_offer_qty
     , sum(a.fee_net_amount)           as calcu_offer_unit_price --  这种场景这样取值不对
     , a.ds
from (select a.order_no
           , a.offer_no
           , a.offer_id
           , a.plucode
           , a.product_qty
           , a.Quantity
           , a.fee_net_amount
           , a.offer_price
           , a.validfrom
           , a.ds
      from rws_pams_report_prd.fct_trans_sub_order_product_di a
      where a.AttractionGroupType in ('Multiple', 'Single')
        and a.NumOfPax is null
        and (a.VoucherOnly = 'Yes' or (a.tickettype not in ('Voucher', 'Others') and a.VoucherOnly = 'No'))
        and (a.fee_net_amount <> 0 or (a.fee_net_amount = 0 and a.tickettype = 'MPM'))
        and a.ds = '100031') a
group by a.order_no
       , a.offer_no
       , a.plucode
       , a.Quantity
       , a.offer_price
       , a.validfrom
       , a.ds;


drop table if exists rws_pams_report_prd.dws_calculate_offer_qty_price_tmp3;
create table if not exists rws_pams_report_prd.dws_calculate_offer_qty_price_tmp3
as
--case 3: 团体票场景
select a.order_no
     , a.offer_no
     , a.plucode
     , a.visualid
     , cast(a.numOfPax as bigint) as calcu_offer_qty
     , a.product_basic_price      as calcu_offer_unit_price
     , a.ds
from (select distinct a.order_no
                    , a.offer_no
                    , a.offer_id
                    , a.plucode
                    , a.visualid
                    , a.product_basic_price
                    , a.numOfPax
                    , a.ds
      from rws_pams_report_prd.fct_trans_sub_order_product_di a
      where a.numOfPax is not null
        and a.fee_net_amount <> 0
        and a.ds = '100031') a
group by a.order_no
       , a.offer_no
       , a.plucode
       , a.visualid
       , a.numOfPax
       , a.product_basic_price
       , a.ds;