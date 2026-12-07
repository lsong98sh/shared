--*****************************************
-- pams_generate_ticket_fct_tables_1.1.1

--upd 2021-01-17 可能由于dataphin版本变更，代码文件突然不能保存和执行，所以将1.1 拆分成1.1.1和1.1.2
--*****************************************

--cmd table 1，订单商品信息
-- 2020-10-16，对PKG的offer，拆分成item， PKG plu -> Item plu
--2021-12-16 dtp_pams_trans_trans_order与dtp_pams_agent_agent_commission_fee 关联为导致重复数据，所以重复写这部分关联逻辑
drop table if exists rws_pams_report_prd.PAMS_AGENT_COMMISSION_FEE_AMOUNT_REFUND_TMP;
create table if not exists rws_pams_report_prd.PAMS_AGENT_COMMISSION_FEE_AMOUNT_REFUND_TMP as
SELECT distinct trans.order_no
              , trans.trans_type
              , trans.relation_order_no
              , agent.commission_fee_amount
              , agent.commission_tax_amount
              , agent.commission_status_time
              , agent.commission_status
              , agent.commission_type
              , agent.fee_id
              , agent.ds
FROM (SELECT tor.order_no
           , tor.trans_type
           , tor.relation_order_no
           , tsops.spec_value
      FROM rws_pams_report_prd.dtp_pams_trans_trans_order tor
         , rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec tsops
      WHERE tor.order_no = tsops.order_no
        AND tsops.spec_name IN ('VisualId', 'PackageSpec')
        AND tor.trans_type = 'refund'
        and tor.ds = 100031
        and tsops.ds = 100031) trans
   , (SELECT af.order_no
           , acfc.commodity_inst_id
           , af.commission_fee_amount
           , af.commission_tax_amount
           , af.commission_status_time
           , af.commission_status
           , af.commission_type
           , af.fee_id
           , af.ds
      FROM rws_pams_report_prd.dtp_pams_agent_agent_commission_fee af
         , rws_pams_report_prd.dtp_pams_agent_agent_commission_fee_commodity acfc
      WHERE af.fee_id = acfc.fee_id
        AND af.commission_status = 'Fixed_Refund'
        AND af.ds = 100031
        and acfc.ds = 100031) agent
WHERE trans.relation_order_no = agent.order_no
  and (
    agent.commodity_inst_id = trans.spec_value
        OR trans.spec_value LIKE concat('%', agent.commodity_inst_id, '%')
    );


drop table if exists rws_pams_report_prd.pams_agent_get_order_gst_rate_tmp;
create table if not exists rws_pams_report_prd.pams_agent_get_order_gst_rate_tmp as
SELECT aa1.order_No,
       aa1.create_time,
       aa1.item_value gst_rate,
       aa1.start_time,
       aa1.end_time,
       aa1.ds
FROM (SELECT b1.order_No,
             b1.create_time,
             b2.item_value,
             b2.start_time,
             b2.end_time,
             b1.ds
      FROM (SELECT a1.order_no,
                   MAX(
                           CASE
                               WHEN length(a2.relation_order_no) > 0 THEN a2.trans_time
                               ELSE a1.create_time
                               END
                   ) create_time,
                   a1.ds
            FROM (select *
                  from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product
                  where ds = 100031) a1
                     LEFT JOIN (SELECT a.order_no,
                                       a.relation_order_no,
                                       MAX(b.trans_time) trans_time
                                FROM (select relation_order_no,
                                             order_no
                                      from rws_pams_report_prd.dtp_pams_trans_trans_order
                                      where ds = 100031) a
                                         INNER JOIN (select order_no,
                                                            trans_time
                                                     from rws_pams_report_prd.dtp_pams_trans_trans_order
                                                     where ds = 100031) b ON a.relation_order_no = b.order_no
                                GROUP BY a.order_no,
                                         a.relation_order_no) a2 ON a1.order_no = a2.order_no
                AND a1.ds = 100031
            GROUP BY a1.order_no,
                     a1.ds) b1
               INNER JOIN (SELECT item_value,
                                  start_time,
                                  end_time,
                                  ds
                           FROM rws_pams_report_prd.dtp_pams_prod_prod_common_config
                           WHERE SUB_FUNC = 'GST_RATE_CONFIG'
                             AND SUB_FUN_NAME = 'GST Rate Config'
                             AND ds = '100031') b2 ON b1.ds = b2.ds) aa1
WHERE aa1.create_time >= aa1.start_time
  AND aa1.create_time < aa1.end_time;

drop table if exists rws_pams_report_prd.fct_trans_sub_order_product_tmp;
create table if not exists rws_pams_report_prd.fct_trans_sub_order_product_tmp
as
select a.sub_order_prod_id
     , a.offer_id
     , a.order_no
     , a.offer_no
     , case
           when h11.spec_value is not null -- PKG
               then decode(h11_json.originprice, '', '0', h11_json.originprice)
           else a.product_basic_price
    end                                                                     as product_basic_price
     , case
           when h11.spec_value is not null -- PKG
               then decode(h11_json.originprice, '', '0', h11_json.originprice)
           else a.origin_price
    end                                                                     as origin_price
     , a.inure_time
     , a.product_type
     , case
           when h11.spec_value is not null -- PKG
               then --nvl(decode(h11_json.qty,'',1),1)
               nvl(decode(h11_json.qty, '', '1', h11_json.qty), 1)
           else a.product_qty
    end                                                                     as product_qty
     , b.tax_rate
     , case
           when h11.spec_value is not null -- PKG
               then decode(h11_json.originprice, '', '0', h11_json.originprice)
           else b.fee_net_amount
    end                                                                     as fee_net_amount
     , case
           when h11.spec_value is not null and h11_json.tax_amount is not null-- PKG
               then round(h11_json.tax_amount, 2)
           when h11.spec_value is not null
               then round(
                   (decode(h11_json.originprice, '', '0', h11_json.originprice)
                       /
                    case
                        when b.fee_net_amount = 0
                            then 1
                        else b.fee_net_amount
                        end)
                       * b.tax_amount
               , 2
                    ) -- 按item plu单价占pkg plu总价的比例来算税
           else b.tax_amount
    end                                                                     as tax_amount
     , c.trans_type
     , c.trans_channel
     , c.trans_status
     , nvl(j.status_time, c.trans_time)                                     as trans_time
     , case
           when h11.spec_value is not null -- PKG
               then decode(h11_json.originprice, '', '0', h11_json.originprice)
           else c.trans_fee
    end                                                                     as trans_fee
     , case
           when h11.spec_value is not null -- PKG
               then decode(h11_json.originprice, '', '0', h11_json.originprice)
           else c.trans_net_fee
    end                                                                     as trans_net_fee
     , c.payment_mode
     , c.payment_time
     , c.create_by
     , c.approve_by
     , c.relation_order_no
     , c.external_order_no
     , c.comments
     , d.ta_id                                                              as trans_order_customer_ta_id
     , d.ta_name
     , d.main_ta_id
     , d.main_ta_name
     , d.country_code
     , e.offer_name
     , e.offer_qty
     , e.offer_basic_price
     , case
           when nvl(j.account_book_type, j2.account_book_type) = 'AR_CREDIT'
               then nvl(nvl(j.SOURCE_ACCOUNT_BOOK_ID, j2.SOURCE_ACCOUNT_BOOK_ID), f.peoplesoft_ar_account_id)
           else null
    end                                                                     as peoplesoft_ar_account_id
     , case
           when nvl(j.account_book_type, j2.account_book_type) = 'E_WALLET'
               then nvl(nvl(j.SOURCE_ACCOUNT_BOOK_ID, j2.SOURCE_ACCOUNT_BOOK_ID), f.peoplesoft_ewallet_id)
           else null
    end                                                                     as peoplesoft_ewallet_id
     , f.ta_id                                                              as agent_ta_mapping_ta_id
     , g.ta_id
     , g.market
     , g.sales_person
     , g.company_name
     , g.customer_group
     , g.category
     , case
           when c.payment_mode in ('eWallet', 'CreditCard') and a.product_chanel = 'Galaxy'
               then f.galaxy_ewallet
           when c.payment_mode in ('eWallet', 'CreditCard') and a.product_chanel = 'Vgs'
               then f.snapp_ewallet
           when c.payment_mode in ('AR', 'AR_CREADIT') and a.product_chanel = 'Galaxy'
               then f.galaxy_ar_credit
           when c.payment_mode in ('AR', 'AR_CREADIT') and a.product_chanel = 'Vgs'
               then f.snapp_ar_credit
           else ''
    end                                                                     as galaxy_customer_id
     , g.gst_reg_no
     , case
           when h11.spec_value is not null -- PKG
               then h11_json.plucode
           else h1.spec_value
    end                                                                     as PluCode
     , h2.spec_value                                                        as RwsReferenceNo
     , case
           when h11.spec_value is not null and h11_pludesc.plu_desc is not null -- PKG galaxy
               then h11_pludesc.plu_desc
           when h11.spec_value is not null and h11_pludesc_vgs.plu_desc is not null -- pkg vgs
               then h11_pludesc_vgs.plu_desc
           else h3.spec_value
    end                                                                     as PluDescription
     , case
           when h11.spec_value is not null -- PKG
               then h11_json.themeparkcode
           else h4.spec_value
    end                                                                     as Park
     , h5.spec_value                                                        as SessionTime
     , case
           when h11.spec_value is not null -- PKG
               then h11_json.agegroup
           else h6.spec_value
    end                                                                     as AgeGroup
     , case
           when h11.spec_value is not null -- PKG
               then h11_json.visualid
           else h7.spec_value
    end                                                                     as VisualId
     , h8.spec_value                                                        as VisitDate
     , case
           when h11.spec_value is not null -- PKG
               then h11_json.admission
           else h9.spec_value
    end                                                                     as Admission
     , case
           when h11.spec_value is not null -- PKG
               then h11_json.tickettype
           else h10.spec_value
    end                                                                     as TicketType
     , h11.spec_value                                                       as PackageSpec
     , case
           when h11.spec_value is not null -- PKG
               then --nvl(decode(w.park_name,'',h11_json.themeparkcode),h11_json.themeparkcode)
               w.booking_category_name
           else h12.spec_value
    end                                                                     as ParkName
     , h13.spec_value                                                       as NumOfPax
     , h14.spec_value                                                       as NumOfPaxReal
     , h15.spec_value                                                       as Quantity
     , h16.spec_value                                                       as VidRefundGroup
     --,h17.sum_voucher_price --一张票赠送的Voucher金额之和
     , h17.benefit_voucher_amount                                                                            --一张票赠送的Voucher金额之和
     , h17.benefit_voucher_tax                                                                               --一张票赠送的Voucher的GSt之和
     -- ,h18.spec_value as ValidFrom
     -- ,h19.spec_value as ValidTo
     , case
           when h11.spec_value is not null -- PKG
               then case
                        when substr(h20_json.validFrom, -4, 4) = '0000' then substr(a.inure_time, 1, 10)
                        else h20_json.validFrom end
           when h11.spec_value is null and h18.spec_value is null --不是PKG, ValidFrom属性又是空，则是团队票，从json里取
               then case when substr(h20_json.validFrom, 5, 1) <> '-' then a.inure_time else h20_json.validFrom end
           else h18.spec_value
    end                                                                     as ValidFrom
     , case
           when h11.spec_value is not null -- PKG
               then case
                        when substr(h20_json.validTo, -4, 4) = '0000' then substr(a.inure_time, 1, 10)
                        else h20_json.validTo end
           when h11.spec_value is null and h19.spec_value is null --不是PKG, ValidTo属性又是空，则是团队票，从json里取
               then case when substr(h20_json.validFrom, 5, 1) <> '-' then a.inure_time else h20_json.validTo end
           else h19.spec_value
    end                                                                     as ValidTo
     , i.OFFER_IDENTIFIER
     , i.offer_description
     , nvl(j.transaction_id, j2.transaction_id)                             as transaction_id
     , nvl(j.account_book_type, j2.account_book_type)                       as account_book_type
     , nvl(j.account_book_id, j2.account_book_id)                           as account_book_id
     , nvl(j.ta_reference_no, j2.ta_reference_no)                           as ta_reference_no
     , nvl(j.tran_type, j2.tran_type)                                       as tran_type
     , case
           when c.trans_type = 'booking'
               then k.filename
           when c.trans_type = 'refund'
               then k2.filename
           else nvl(k.filename, k2.filename)
    end                                                                     as filename
     , case
           when c.trans_type = 'booking'
               then k3.filename
           when c.trans_type = 'refund'
               then k4.filename
           else nvl(k3.filename, k4.filename)
    end                                                                     as invoice_no
     , l.fee_id
     , l.commission_type                                                    as Agent_Commission_Fee_commission_type
     , l.commission_status_time
     , m.DICT_NAME                                                          as DICT_NAME_category_name       --agent_dictionary: category_name DICT_SUB_TYPE=1004
     , m1.DICT_NAME                                                         as DICT_NAME_customer_group_name --agent_dictionary: customer_group_name DICT_TYPE=1004
     , m2.DICT_NAME                                                         as DICT_NAME_ta_market_name      --agent_dictionary: market_name DICT_SUB_TYPE=1006
     , n.content_value                                                                                       --这个逻辑有问题，能关联出多条记录
     , o.delivery_mode
     , o.reference_no
     , o.country
     , o.coba_plu
     , o.delivery_unit_amount
     , o.delivery_count
     , o.delivery_total_amount
     , p1.role_name_list                                                    as create_by_role_name_list
     , p2.role_name_list                                                    as approve_by_role_name_list
     , q.spec_value                                                         as ORDER_SOURCE_CHANNEL
     , q2.spec_value                                                        as partnersInvoiceNo
     , to_char(to_date(lp.spec_value, 'yyyy-mm-dd hh:mi:ss'), 'yyyy-mm-dd') as redressBCInPCC
     -- ,'' as content_value
     , r.MPGS_ORDER_ID
     , s.MPGS_ORDER_ID                                                      as TOPUP_MPGS_ORDER_ID
     , case
           when j.tran_type in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then s.MPGS_ORDER_ID
           else r.MPGS_ORDER_ID
    end                                                                     as payment_reference_id
     , t.item
     , t.item_name
     , u.spec_value                                                         as AttractionGroupType
     , u2.spec_value                                                        as VoucherOnly
     , u3.spec_value                                                        as BundleName
     , decode(u4.spec_value, 'false', 'N', 'true', 'Y', v.Fixed_com_flag)   as Fixed_com_flag
     --,v.Fixed_com_flag
     , v.commission_flag
     , a.product_No
     , a.ds
from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product a
         left outer join
     (select order_no
           , sub_order_prod_id
           , tax_rate
           , sum(fee_net_amount) as fee_net_amount
           , sum(tax_amount)     as tax_amount
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_fee
      where ds = '100031'
      group by order_no
             , sub_order_prod_id
             , tax_rate) b
     on a.order_no = b.order_no
         and a.sub_order_prod_id = b.sub_order_prod_id
         inner join
     rws_pams_report_prd.dtp_pams_trans_trans_order c
     on a.order_no = c.order_no
         and c.ds = '100031'
         left outer join
     (select distinct order_no
                    , ta_id
                    , ta_name
                    , main_ta_id
                    , main_ta_name
                    , country_code
      from rws_pams_report_prd.dtp_pams_trans_trans_order_customer
      where sub_order_product_id = 0
        and ds = '100031') d
     on a.order_no = d.order_no
         left outer join
     rws_pams_report_prd.dtp_pams_trans_trans_order_offer e
     on a.order_no = e.order_no
         and a.offer_id = e.offer_id
         and e.ds = '100031'
         left outer join
     rws_pams_report_prd.dtp_pams_agent_agent_ta_mapping f
--on      d.ta_id = f.ta_id  
     on d.main_ta_id = f.ta_id -- modified on 5 Aug 2020 based on the doc.
         and f.ds = '100031'
         left outer join
     rws_pams_report_prd.dtp_pams_agent_agent_ta_company_info g
--on      d.ta_id = g.ta_id        
     on d.main_ta_id = g.ta_id -- modified on 5 Aug 2020 based on the doc.
         and g.ds = '100031'
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'PluCode'
        and ds = '100031') h1
     on a.order_no = h1.order_no
         and a.sub_order_prod_id = h1.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'RwsReferenceNo'
        and ds = '100031') h2
     on a.order_no = h2.order_no
         and a.sub_order_prod_id = h2.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'PluDescription'
        and ds = '100031') h3
     on a.order_no = h3.order_no
         and a.sub_order_prod_id = h3.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'Park'
        and ds = '100031') h4
     on a.order_no = h4.order_no
         and a.sub_order_prod_id = h4.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'SessionTime'
        and ds = '100031') h5
     on a.order_no = h5.order_no
         and a.sub_order_prod_id = h5.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'AgeGroup'
        and ds = '100031') h6
     on a.order_no = h6.order_no
         and a.sub_order_prod_id = h6.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'VisualId'
        and ds = '100031') h7
     on a.order_no = h7.order_no
         and a.sub_order_prod_id = h7.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'VisitDate'
        and ds = '100031') h8
     on a.order_no = h8.order_no
         and a.sub_order_prod_id = h8.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'Admission'
        and ds = '100031') h9
     on a.order_no = h9.order_no
         and a.sub_order_prod_id = h9.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'TicketType'
        and ds = '100031') h10
     on a.order_no = h10.order_no
         and a.sub_order_prod_id = h10.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_spec_id
                    , sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'PackageSpec'
        and ds = '100031') h11
     on a.order_no = h11.order_no
         and a.sub_order_prod_id = h11.sub_order_prod_id
         left outer join --对PKG的订单，一条拆成多条， PKG PLU -> Item PLU
    rws_pams_report_prd.temp_pams_order_json_decode h11_json
                         on a.order_no = h11_json.pams_order_no
                             and h11.sub_order_prod_spec_id = h11_json.sub_order_prod_spec_id
         left outer join
     rws_pams_report_prd.dtp_pams_prod_prod_galaxy_plu_basic h11_pludesc
     on h11_json.plucode = h11_pludesc.plu_code
         and h11_pludesc.ds = '100031'
         left outer join
     dtp_pams_prod_ticket_product_detail h11_pludesc_vgs
     on h11_json.plucode = h11_pludesc_vgs.plu_code
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'ParkName'
        and ds = '100031') h12
     on a.order_no = h12.order_no
         and a.sub_order_prod_id = h12.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'NumOfPax'
        and ds = '100031') h13
     on a.order_no = h13.order_no
         and a.sub_order_prod_id = h13.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'NumOfPaxReal'
        and ds = '100031') h14
     on a.order_no = h14.order_no
         and a.sub_order_prod_id = h14.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'Quantity'
        and ds = '100031') h15
     on a.order_no = h15.order_no
         and a.sub_order_prod_id = h15.sub_order_prod_id
         left outer join
     (select distinct order_no,
                      product_no,
                      sub_order_prod_id,
                      spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'VidRefundGroup'
        and ds = '100031') h16
     on a.order_no = h16.order_no
         and a.product_no = h16.product_no
         and a.sub_order_prod_id = h16.sub_order_prod_id
         left outer join
     (select a.order_no
           , a.spec_value          as VidRefundGroup
           , sum(c.fee_net_amount) as benefit_voucher_amount
           , sum(c.tax_amount)     as benefit_voucher_tax
      from (select order_no,
                   product_no,
                   sub_order_prod_id,
                   spec_value
            from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
            where spec_name = 'VidRefundGroup'
              and ds = '100031') a
               inner join
           (select order_no,
                   product_no,
                   sub_order_prod_id
            from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
            where spec_name = 'TicketType'
              and spec_value = 'Voucher'
              and ds = '100031') b
           on a.order_no = b.order_no
               and a.product_no = b.product_no
               and a.sub_order_prod_id = b.sub_order_prod_id
               inner join
           (select order_no,
                   product_no,
                   sub_order_prod_id,
                   fee_net_amount,
                   tax_amount
            from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_fee
            where ds = '100031') c
           on a.order_no = c.order_no
               and a.product_no = c.product_no
               and a.sub_order_prod_id = c.sub_order_prod_id

      group by a.order_no
             , a.spec_value) h17
     on a.order_no = h17.order_no
         and h16.spec_value = h17.VidRefundGroup
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'ValidFrom'
        and ds = '100031') h18
     on a.order_no = h18.order_no
         and a.sub_order_prod_id = h18.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'ValidTo'
        and ds = '100031') h19
     on a.order_no = h19.order_no
         and a.sub_order_prod_id = h19.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_spec_id
                    , sub_order_prod_id
                    , order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'TicketNumOfPax'
        and ds = '100031') h20
     on a.order_no = h20.order_no
         and a.sub_order_prod_id = h20.sub_order_prod_id
         left outer join --对PKG的订单，一条拆成多条， PKG PLU -> Item PLU
    rws_pams_report_prd.temp_pams_order_validdate_json_decode h20_json
                         on a.order_no = h20_json.pams_order_no
                             and h20.sub_order_prod_spec_id = h20_json.sub_order_prod_spec_id
                             and (case
                                      when h11_json.visualid is null
                                          then h7.spec_value
                                      when h11_json.bar_code is null or h11_json.bar_code = ''
                                          then h11_json.visualid
                                      else
                                          h11_json.bar_code
                                 end) =
                                 (case
                                      when h20_json.bar_code is null or h11_json.bar_code = ''
                                          then h20_json.visualid
                                      else
                                          h20_json.bar_code
                                     end) -- important
--h11_json.visualid = h20_json.visualid -- important
         left outer join
     rws_pams_report_prd.dtp_pams_prod_prod_offer_profile i
     on a.offer_no = i.offer_no
         and i.ds = '100031'
         left outer join
     (select REFERENCE_NO
           , transaction_id
           , account_book_type
           , account_book_id
           , ta_reference_no
           , tran_type
           , status_time
           , remark
           , source_account_book_id
      from rws_pams_report_prd.dtp_pams_agent_account_book_flow
      where tran_type in ('COMMISSION_KICK_BACK')
        and ds = '100031') j
     on a.order_no = j.REFERENCE_NO
         left outer join
     (select REFERENCE_NO
           , transaction_id
           , account_book_type
           , account_book_id
           , ta_reference_no
           , tran_type
           , remark
           , source_account_book_id
      from rws_pams_report_prd.dtp_pams_agent_account_book_flow
      where tran_type in ('COMMISSION_RETURN')
        and ds = '100031') j2
     on a.order_no = j2.REFERENCE_NO
         left outer join
     (select order_no
           , fee_id
           , commission_type
           , commission_status_time
      from rws_pams_report_prd.dtp_pams_agent_agent_commission_fee
      where commission_type = 'Fixed'
        and commission_status = 'Fixed_Complete'
        and ds = '100031') l
     on a.order_no = l.order_no
         left outer join
     (select order_no
           , fee_id
           , commission_type
           , commission_status_time
      from rws_pams_report_prd.PAMS_AGENT_COMMISSION_FEE_AMOUNT_REFUND_TMP
      where commission_type = 'Fixed'
        and commission_status = 'Fixed_Refund'
        and ds = '100031') l2
--on      a.order_no = l2.order_no
     on a.order_no = l2.order_no
         left outer join
     (select pams_booking_id
           , transaction_date as spec_value
      from (select pams_booking_id
                 , transaction_date
                 , ROW_NUMBER() OVER(PARTITION BY pams_booking_id
                        ORDER BY transaction_date desc
                        ) RM
            from rws_pams_report_prd.report_fixed_commission_support a
            where (bci_no like '%R' or pcc_no like '%R')
              and ds = '100031') t
      where t.rm = 1) lp
     on a.order_no = lp.pams_booking_id
         left outer join -- 导致多条记录，变成203504
    (select invoice_date
          , ta_id
          , filename
          , account_book_id
     from (select invoice_date
                , ta_id
                , filename
                , account_book_id
                , ROW_NUMBER() OVER(PARTITION BY invoice_date, ta_id, account_book_id
                    ORDER BY a.created_time desc
                        ,a.id desc
                    ) RM
           from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
           where substr(a.filename, 1, 3) in ('PCC', 'PFC')
             and substr(a.filename, 1, 4) not in ('PCCN', 'PFCN')
             and (a.type is null or a.type = 'normal') -- 2021-03-16 修改，业务侧需求变更，新增了type字段，做相应业务变更。
              --and     ta_id = 117
              --and     invoice_date = '2022-06-17'
          ) t
     where t.rm = 1) k
                         on j.account_book_id = k.account_book_id
                             and g.ta_id = k.ta_id
                             and case
                                     when lp.spec_value is not null
                                         then to_char(
                                             dateadd(to_date(l.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'),
                                             'yyyy-mm-dd')
                                     else to_char(
                                             dateadd(to_date(l.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'),
                                             'yyyy-mm-dd')
                                     end = substr(k.invoice_date, 1, 10)

         left outer join
     (select order_No, max(gst_rate) gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_order_gst_rate_tmp
      group by order_No, ds) a1
     on a.order_No = a1.order_no
         left outer join -- 导致多条记录，变成203504
    (select invoice_date
          , ta_id
          , filename
          , account_book_id
          , gst_rate
     from (select invoice_date
                , ta_id
                , filename
                , account_book_id
                , gst_rate
                , ROW_NUMBER() OVER(PARTITION BY invoice_date, ta_id, account_book_id,gst_rate
                    ORDER BY a.created_time desc
                        ,a.id desc
                    ) RM
           from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
           where substr(a.filename, 1, 4) in ('PCCN', 'PFCN')
             and (a.type is null or a.type = 'normal') -- 2021-03-16 修改，业务侧需求变更，新增了type字段，做相应业务变更。
          ) t
     where t.rm = 1) k2
                         on j2.account_book_id = k2.account_book_id
                             and g.ta_id = k2.ta_id
--and     a1.gst_rate = k2.gst_rate
                             and cast(a1.gst_rate as int) = cast(k2.gst_rate as int)
                             and case
                                     when lp.spec_value is not null
                                         then to_char(
                                             dateadd(to_date(l2.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1,
                                                     'dd'), 'yyyy-mm-dd')
                                     else to_char(dateadd(to_date(l2.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1,
                                                          'dd'), 'yyyy-mm-dd')
                                     end = substr(k2.invoice_date, 1, 10)
         left outer join
     (select invoice_date
           , ta_id
           , filename
           , account_book_id
      from (select invoice_date
                 , ta_id
                 , filename
                 , account_book_id
                 , ROW_NUMBER() OVER(PARTITION BY invoice_date, ta_id, account_book_id
                        ORDER BY a.created_time desc
                            ,a.id desc
                        ) RM
            from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 3) = 'PTU'
              and substr(a.filename, 1, 4) not in ('PTUN')
              and (a.type is null or a.type = 'normal') -- 2021-03-16 修改，业务侧需求变更，新增了type字段，做相应业务变更。
           ) t
      where t.rm = 1) k3
     on j.account_book_id = k3.account_book_id
         and g.ta_id = k3.ta_id
         and case
                 when lp.spec_value is not null
                     then to_char(dateadd(to_date(l.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'),
                                  'yyyy-mm-dd')
                 else to_char(dateadd(to_date(l.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'), 'yyyy-mm-dd')
                 end = substr(k3.invoice_date, 1, 10)
         left outer join
     (select invoice_date
           , ta_id
           , filename
           , account_book_id
      from (select invoice_date
                 , ta_id
                 , filename
                 , account_book_id
                 , ROW_NUMBER() OVER(PARTITION BY invoice_date, ta_id, account_book_id
                        ORDER BY a.created_time desc
                            ,a.id desc
                        ) RM
            from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 4) in ('PTCN')
              and (a.type is null or a.type = 'normal') -- 2021-03-16 修改，业务侧需求变更，新增了type字段，做相应业务变更。
           ) t
      where t.rm = 1) k4
     on j2.account_book_id = k4.account_book_id
         and g.ta_id = k4.ta_id
         and case
                 when lp.spec_value is not null
                     then to_char(dateadd(to_date(l2.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'),
                                  'yyyy-mm-dd')
                 else to_char(dateadd(to_date(l2.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'), 'yyyy-mm-dd')
                 end = substr(k4.invoice_date, 1, 10)
         left outer join -- 203504
    (select DICT_TYPE
          , DICT_SUB_TYPE
          , DICT_ID
          , DICT_NAME
     from rws_pams_report_prd.dtp_pams_agent_agent_dictionary
     where ds = '100031'
       and DICT_SUB_TYPE = 1004) m
                         on g.category = m.DICT_ID
         left outer join
     (select DICT_TYPE
           , DICT_SUB_TYPE
           , DICT_ID
           , DICT_NAME
      from rws_pams_report_prd.dtp_pams_agent_agent_dictionary
      where ds = '100031'
        and DICT_TYPE = 1004) m1
     on g.customer_group = m1.DICT_ID
         and g.category = m1.DICT_SUB_TYPE
         left outer join
     (select DICT_TYPE
           , DICT_SUB_TYPE
           , DICT_ID
           , DICT_NAME
      from rws_pams_report_prd.dtp_pams_agent_agent_dictionary
      where ds = '100031'
        and DICT_SUB_TYPE = 1006) m2
     on g.market = m2.DICT_ID
         left outer join --变成204367
    (select RESOURCE_NO
          , content_value
     from (select RESOURCE_NO
                , content_value
                , ROW_NUMBER() OVER(PARTITION BY a.RESOURCE_NO ORDER BY decode(a.content_language,'en-us','A','B'),id ASC) RM
           from rws_pams_report_prd.dtp_pams_prod_prod_content a
           where RESOURCE_TYPE = 'offer'
             and CONTENT_TYPE = 'longDescription'
             and ds = '100031') t
     where t.RM = 1) n
                         on e.offer_no = n.RESOURCE_NO
         left outer join
     (select distinct order_no
                    , offer_id
                    , delivery_mode
                    , reference_no
                    , country
                    , coba_plu
                    , delivery_unit_amount
                    , delivery_count
                    , delivery_total_amount
      from rws_pams_report_prd.dtp_pams_trans_trans_order_delivery
      where ds = '100031') o
     on case
            when c.trans_type in ('refund', 'booking')
                then a.order_no
            when c.trans_type = 'revalidation'
                then c.relation_order_no
            end = o.order_no
--and     a.offer_id = o.offer_id
         and e.offer_id = o.offer_id
         left outer join
     (select a.user_code
           , wm_concat(',', b.role_name) as role_name_list
           , a.ds
      from rws_pams_report_prd.dtp_pams_user_user_user_role a
               inner join
           rws_pams_report_prd.dtp_pams_user_user_role b
           on a.role_code = b.role_code
               and b.ds = '100031'

      where a.ds = '100031'
      group by a.user_code
             , a.ds) p1
     on c.create_by = p1.user_code
         left outer join
     (select a.user_code
           , wm_concat(',', b.role_name) as role_name_list
           , a.ds
      from rws_pams_report_prd.dtp_pams_user_user_user_role a
               inner join
           rws_pams_report_prd.dtp_pams_user_user_role b
           on a.role_code = b.role_code
               and b.ds = '100031'

      where a.ds = '100031'
      group by a.user_code
             , a.ds) p2
     on c.approve_by = p2.user_code
         left outer join
     (select distinct order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_order_spec
      where spec_name = 'ORDER_SOURCE_CHANNEL'
        and ds = '100031') q
     on a.order_no = q.order_no
         left outer join
     (select distinct order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_order_spec
      where spec_name = 'partnersInvoiceNo'
        and ds = '100031') q2
     on case
            when c.trans_type = 'booking'
                then a.order_no
            when c.trans_type in ('refund', 'revalidation')
                then c.relation_order_no
            end = q2.order_no
         left outer join
     (select distinct payment_order_id
                    , MPGS_ORDER_ID
      from rws_pams_report_prd.dtp_pams_paymt_payment_mpgs_trans_record
      where ds = '100031') r
     on to_char(r.payment_order_id) = c.payment_no
         left outer join
     (select distinct a.ALIAS_ORDER_ID
                    , b.MPGS_ORDER_ID
      from rws_pams_report_prd.dtp_pams_paymt_payment_order a
               inner join
           rws_pams_report_prd.dtp_pams_paymt_payment_mpgs_trans_record b
           on a.ID = b.PAYMENT_ORDER_ID
               and b.ds = '100031'

      where a.ds = '100031') s
     on GET_JSON_OBJECT(j.Remark, '$.PAYMENT_ORDER_ID') = s.ALIAS_ORDER_ID
--and     a.sub_order_no = q2.sub_order_no          
         left outer join
     (select distinct item
                    , item_name
      from rws_pams_report_prd.dtp_pams_prod_prod_common_config
      where sub_func = 'TICKET_TYPE'
        and ds = '100031') t
     on h10.spec_value = t.item
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_order_offer_spec
      where spec_name = 'AttractionGroupType'
        and ds = '100031') u
     on a.order_no = u.order_no
         and a.offer_id = u.offer_id
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_order_offer_spec
      where spec_name = 'VoucherOnly'
        and ds = '100031') u2
     on a.order_no = u2.order_no
         and a.offer_id = u2.offer_id
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_order_offer_spec
      where spec_name = 'BundleName'
        and ds = '100031') u3
     on a.order_no = u3.order_no
         and a.offer_id = u3.offer_id
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_order_offer_spec
      where spec_name = 'fixCommissionFlag'
        and ds = '100031') u4
     on a.order_no = u4.order_no
         and a.offer_id = u4.offer_id
         left outer join
     (select a.order_no
           , case
                 when count(e.commission_type) > 0
                     then 'Y'
                 else 'N'
             end as Fixed_com_flag
           , case
                 when count(d.commission_type) > 0
                     then 'Y'
                 else 'N'
             end as commission_flag
      from rws_pams_report_prd.dtp_pams_agent_agent_commission_order_commodity_catalog a
               inner join
           rws_pams_report_prd.dtp_pams_agent_agent_commission_commodity_catalog b
           on a.commodity_path = b.commodity_path
               and b.ds = '100031'
               inner join
           rws_pams_report_prd.dtp_pams_agent_agent_commission_commodity_binding c
           on b.commodity_catalog_id = c.commodity_catalog_id
               and c.ds = '100031'
               inner join
           rws_pams_report_prd.dtp_pams_agent_agent_commission_template d
           on c.tpl_id = d.tpl_id
               and d.status = 'Active'
               and d.commission_value is not null
               and d.ds = '100031'
               left outer join
           rws_pams_report_prd.dtp_pams_agent_agent_commission_template e
           on c.tpl_id = e.tpl_id
               and e.status = 'Active'
               and e.commission_type = 'Fixed'
               and d.commission_value is not null
               and e.ds = '100031'

      where a.commodity_type = 'Plu'
        and a.ds = '100031'
      group by a.order_no) v
     on case
            when c.trans_type = 'booking'
                then a.order_no
            when c.trans_type in ('refund', 'revalidation')
                then c.relation_order_no
            end = v.order_no
         left outer join
     rws_pams_report_prd.dtp_pams_prod_prod_config_booking_category w
     on h11_json.themeparkcode = w.booking_category_code
         and w.ds = '100031'

where a.ds = '100031';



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
     , a.commission_gst_amount commission_tax_amount --后续业务侧新加的字段
     -- ,a.commission_tax_amount
     --,a.attendance_number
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
      from rws_pams_report_prd.dtp_pams_trans_trans_order_customer
      where sub_order_product_id = 0
        and ds = '100031') f
     on a.order_no = f.order_no
         left outer join
     rws_pams_report_prd.dtp_pams_agent_agent_ta_company_info g
     on f.main_ta_id = g.ta_id
         and g.ds = '100031'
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
from rws_pams_report_prd.dtp_pams_trans_trans_order_offer a
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_order_offer_spec
      where spec_name = 'AttractionGroupType'
        and ds = '100031') b
     on a.order_no = b.order_no
         and a.offer_id = b.offer_id
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_order_offer_spec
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
from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_fee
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
              , b.plu_desc
              , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_di a
         left outer join
     rws_pams_report_prd.dtp_pams_prod_prod_galaxy_plu_basic b
     on a.coba_plu = b.plu_code
         and b.ds = '100031'
         left outer join
     (select distinct a.external_order_no
                    , c.card_type
      from rws_pams_report_prd.dtp_pams_paymt_payment_order a
               inner join
           rws_pams_report_prd.dtp_pams_paymt_payment_sub_order b
           on a.id = b.payment_order_id
               and b.ds = '100031'
               inner join
           rws_pams_report_prd.dtp_pams_paymt_payment_gateway_config c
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
               inner join
           (select a.order_no,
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
           , a.validfrom
           , a.ds
      from rws_pams_report_prd.fct_trans_sub_order_product_di a
      where a.AttractionGroupType in ('Multiple', 'Single')
        and a.NumOfPax is null
        and (a.VoucherOnly = 'Yes' or (a.tickettype not in ('Voucher', 'Others') and a.VoucherOnly = 'No'))
        and a.fee_net_amount <> 0
        and a.ds = '100031') a
group by a.order_no
       , a.offer_no
       , a.plucode
       , a.Quantity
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