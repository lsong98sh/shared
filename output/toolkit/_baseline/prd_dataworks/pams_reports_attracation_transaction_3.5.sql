insert
overwrite table rws_pams_report_prd.dtp_temp_subs_prod_total
select a.sub_order_prod_id,
       a.order_no,
       a.offer_no,
       a.product_name,
       a.product_no,
       a.product_basic_price      unit_price,
       b.spec_value as            ValidFrom,
       c.spec_value as            ValidTo,
       count(a.sub_order_prod_id) product_qty,
       sum(a.product_basic_price) subtotal,
       a.offer_id
from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT a
         left outer join
     (select distinct sub_order_prod_id, order_no, spec_value
      from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
      where spec_name = 'ValidFrom'
        and ds = '100031') b
     on a.order_no = b.order_no and a.sub_order_prod_id = b.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id, order_no, spec_value
      from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
      where spec_name = 'ValidTo'
        and ds = '100031') c
     on a.order_no = c.order_no and a.sub_order_prod_id = c.sub_order_prod_id

where offer_type = 'Attraction'
  and ds = 100031
group by a.sub_order_prod_id, a.order_no, a.offer_no, a.product_name, a.product_no, a.product_basic_price, b.spec_value,
         c.spec_value, a.offer_id;


insert
overwrite table rws_pams_report_prd.dtp_temp_subs_prod_total
select distinct *
from rws_pams_report_prd.dtp_temp_subs_prod_total;


insert
overwrite table rws_pams_report_prd.dws_Attraction_Transaction_Report_temp
select *
from (select 'PAMS'                                                                                  Source,
             a.trans_channel                                                                         Sales_Channel,
             a.update_time                                                                           Transaction_Date,
             a.trans_month,
             e1.category,
             e3.dict_name                                                                            category_name,
             e1.customer_group                                                                       Category_Type,
             e2.dict_name                                                                            Customer_Group,
             e1.company_name                                                                         Customer_Name,
             e.main_ta_id,
             case
                 when a.payment_mode = 'eWallet' then g3.peoplesoft_ewallet_id
                 when a.payment_mode = 'AR' then g3.peoplesoft_ar_account_id
                 else null end                                                                       source_account_book_id,
             case
                 when h.plu_code like '%PKG%' then h3.theme_park
                 else
                     h.theme_park end                                                                name,
             case when h.plu_code like '%PKG%' then h3.plu_code else h.plu_code end                  plu,
             case when h.plu_code like '%PKG%' then h3.plu_desc else h.plu_desc end                  plu_des,
             j.offer_identifier,
             j.offer_description,
             h.ticket_type,
             h1.item_name                                                                            Age_Group,
             a.order_no                                                                              PAMS_Order_No,
             b2.galaxy_no                                                                            Galaxy_Order_No,
             g1.ta_reference_no                                                                      TA_Reference_No,
             a.payment_mode                                                                          Payment_Mode,
             case
                 when h.plu_code like '%PKG%' then h3.unit_price * nvl(i3.spec_value, 1)
                 else
                     b.unit_price * nvl(i3.spec_value, 1) end                                        Ticket_Price_inc_GST,
             case
                 when h.plu_code like '%PKG%' then
                     round(h3.unit_price / (1 + nvl(h3.gst, 0) / 100), 2) * nvl(i3.spec_value, 1)
                 else round(b.unit_price / (1 + nvl(h.gst, 0) / 100), 2) * nvl(i3.spec_value, 1) end unit_price,
             case
                 when h.plu_code like '%PKG%' then
                     (h3.unit_price - round(h3.unit_price / (1 + nvl(h3.gst, 0) / 100), 2)) * nvl(i3.spec_value, 1)
                 else (b.unit_price - round(b.unit_price / (1 + nvl(h.gst, 0) / 100), 2)) *
                      nvl(i3.spec_value, 1) end                                                      unit_price2,
             case
                 when h3.gst = '0.00' and h.plu_code like '%PKG%' then 'Nil'
                 when h.plu_code like '%PKG%' then concat(int(round(h3.gst,0)),'%')
                 when h.gst = '0.00' then 'Nil'
                 else concat(int(round(h.gst,0)),'%') end                                            GST_Rate,
             case
                 when e1.gst_reg_no is not null then
                     k3.commission_fee_amount
                 else k3.commission_tax_amount + k3.commission_fee_amount end                        Fixed_Comm_Inc_GST,
             case
                 when e1.gst_reg_no is not null then
                     case
                         when h3.gst = '0.00' and h.plu_code like '%PKG%' then k3.commission_fee_amount
                         when h.plu_code like '%PKG%' then round(
                                 k3.commission_fee_amount / (1 + int (round(h3.gst,0))/100), 2)
                         when h.gst = '0.00' then k3.commission_fee_amount
                         else round(k3.commission_fee_amount / (1 + int (round(h.gst,0))/100), 2) end
                 else k3.commission_fee_amount end                                                   Fixed_Comm_Exc_GST,
             case
                 when h.plu_code like '%PKG%' then j1.visualid
                 else
                     i.spec_value end                                                                Ticket_VID,
             case when a.trans_type = 'return revalidation' then '-1' else '1' end                   Quantity,
             nvl(b.expire_time, case
                                    when substr(j2.ValidTo, -4, 4) = '0000' then substr(b.expire_time, 1, 10)
                                    else j2.ValidTo end)                                             Validity_End_Date
              ,
             i2.spec_value                                                                           show_time,
             '',
             a.trans_type,
             e.main_ta_id                                                                            ta,
             getdate(),
             getdate(),
             case when h.plu_code like '%PKG%' then h.plu_code else null end                         pkgplu,
             case when h.plu_code like '%PKG%' then h.plu_desc else null end                         pkgplu_des,
             case
                 when a.payment_mode in ('eWallet', 'AR') then a.payment_mode
                 else
                     l.card_type end                                                                 Settlement_Type,
             case
                 when a.trans_status = 'Complete' or a.trans_status = 'Void' or a.trans_status = 'Cancelled'
                     then 'Successful'
                 else 'Unsuccessful' end                                                             transaction_status,
             case
                 when a.trans_status = 'Complete' or a.trans_status = 'Confirmed' then 'Confirmed'
                 else
                     a.trans_status end                                                              trans_status,
             nvl(b.inure_time, case
                                   when substr(j2.validFrom, -4, 4) = '0000' then substr(b.inure_time, 1, 10)
                                   else j2.validFrom end)                                            Validity_Start_Date,
             b.unit_price                                                                            offer_price
              ,
             case
                 when h.plu_code like '%PKG%' then h5.BOOKING_CATEGORY_NAME
                 else
                     h4.BOOKING_CATEGORY_NAME end                                                    the_name,
             case when h.ticket_type = 'Voucher' then i7.group_type else i5.spec_value end           choice,
             i6.spec_value                                                                           choice_qty,
             case
                 when h.plu_code like '%PKG%' then i.spec_value
                 else
                     null end                                                                        pkg_VID
      from (select order_no,
                   trans_type,
                   trans_tpl_id,
                   trans_channel,
                   trans_status,
                   status_desc,
                   trans_time,
                   trans_fee,
                   revise_time,
                   cancel_time,
                   payment_no,
                   payment_time,
                   trans_month,
                   create_time,
                   comments,
                   trans_voucher_fee,
                   trans_net_fee,
                   trans_voucher_code,
                   voucher_denomination,
                   order_language,
                   sub_trans_status,
                   payment_mode,
                   relation_order_no,
                   update_time,
                   relation,
                   activity_id,
                   cancel_code,
                   modify_time,
                   create_by,
                   update_by,
                   external_order_no,
                   payment_link,
                   payment_card_type,
                   approve_by,
                   ds
            from rws_pams_report_prd.DTP_PAMS_trans_trans_order
            where ds = 100031
            union all
            select order_no,
                   'return revalidation',
                   trans_tpl_id,
                   trans_channel,
                   trans_status,
                   status_desc,
                   trans_time,
                   trans_fee,
                   revise_time,
                   cancel_time,
                   payment_no,
                   payment_time,
                   trans_month,
                   create_time,
                   comments,
                   trans_voucher_fee,
                   trans_net_fee,
                   trans_voucher_code,
                   voucher_denomination,
                   order_language,
                   sub_trans_status,
                   payment_mode,
                   relation_order_no,
                   update_time,
                   relation,
                   activity_id,
                   cancel_code,
                   modify_time,
                   create_by,
                   update_by,
                   external_order_no,
                   payment_link,
                   payment_card_type,
                   approve_by,
                   ds
            from rws_pams_report_prd.DTP_PAMS_trans_trans_order
            where trans_type = 'revalidation'
              and ds = 100031) a
               join rws_pams_report_prd.dtp_temp_subs_prod_total b on a.order_no = b.order_no
               join rws_pams_report_prd.DTP_PAMS_prod_prod_offer_profile j on j.offer_no = b.offer_no
               left join (select order_no, WM_CONCAT(',', spec_value) galaxy_no
                          from (select distinct order_no, spec_value
                                from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                                where spec_name = 'RwsReferenceNo'
                                  and ds = 100031) b
                          group by order_no) b2 on a.order_no = b2.order_no
               join (select distinct order_no, product_no, spec_name, spec_value
                     from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                     where spec_name = 'PluCode'
                       and ds = 100031) d on b.order_no = d.order_no and b.product_no = d.product_no
               left join (select distinct sub_order_prod_id, order_no, product_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'VisualId'
                            and ds = 100031) i on b.sub_order_prod_id = i.sub_order_Prod_id
               left join (select distinct sub_order_prod_spec_id,
                                          sub_order_prod_id,
                                          order_no,
                                          product_no,
                                          spec_name,
                                          spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'PackageSpec'
                            and ds = 100031) i4 on b.sub_order_prod_id = i4.sub_order_Prod_id
               left join (select distinct sub_order_prod_id, order_no, product_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'SessionTime'
                            and ds = 100031) i2 on b.sub_order_prod_id = i2.sub_order_Prod_id
               left join (select distinct sub_order_prod_id, order_no, product_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'NumOfPaxReal'
                            and ds = 100031) i3 on b.sub_order_prod_id = i3.sub_order_Prod_id
               left join (select distinct offer_id, order_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_trans_trans_order_offer_spec
                          where spec_name = 'AttractionGroupType'
                            and ds = 100031) i5 on b.offer_id = i5.offer_id and a.order_no = i5.order_no
               left join (select distinct sub_order_prod_id, order_no, product_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'Quantity'
                            and ds = 100031) i6 on b.sub_order_prod_id = i6.sub_order_Prod_id
               left join (select sub_order_prod_spec_id, sub_order_prod_id, order_no, product_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'TicketNumOfPax'
                            and ds = 100031) i8 on b.sub_order_prod_id = i8.sub_order_Prod_id
               left join rws_pams_report_prd.DTP_PAMS_prod_prod_offer_detail_group i7
                         on b.offer_no = i7.offer_no and i7.group_name = 'Voucher' and i7.ds = 100031
               left join (select distinct reference_no, ta_reference_no, account_book_id, account_id
                          from rws_pams_report_prd.DTP_PAMS_agent_account_book_flow
                          where tran_type = 'BOOKING_ORDER'
                            and ds = 100031) g1 on g1.reference_no = a.order_no
          --left join rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_TA_MAPPING g3 on g1.account_id=g3.account_id and g3.ds=100031 and g3.status = 0
               join rws_pams_report_prd.DTP_PAMS_trans_trans_order_customer e
                    on a.order_no = e.order_no and sub_order_product_id = 0 and e.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_TA_MAPPING g3
                         on e.main_ta_id = g3.ta_id and g3.ds = 100031 and g3.status = 0
               join rws_pams_report_prd.DTP_PAMS_agent_agent_ta_company_info e1
                    on e1.ta_id = e.main_ta_id and e1.ds = 100031

               left join rws_pams_report_prd.DTP_PAMS_agent_agent_dictionary e3
                         on e3.dict_sub_type = '1004' and e3.DICT_ID = e1.category and e3.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_agent_agent_dictionary e2
                         on e2.dict_type = '1004' and e2.dict_id = e1.customer_group and
                            e2.dict_sub_type = e3.dict_id and e2.ds = 100031
               join rws_pams_report_prd.DTP_PAMS_prod_prod_galaxy_plu_basic h on h.plu_code = d.spec_value
          --left join rws_pams_report_prd.DTP_PAMS_prod_prod_galaxy_sub_item_plu h3 on h.plu_code=h3.PACKAGE_PLU_CODE and h3.ds=100031
               left join (SELECT DISTINCT PACKAGE_PLU_CODE, age_group, theme_park, plu_code, gst, unit_price, plu_desc
                          FROM rws_pams_report_prd.DTP_PAMS_prod_prod_galaxy_sub_item_plu
                          WHERE ds = 100031) h3
                         on h.plu_code = h3.PACKAGE_PLU_CODE
          --left join rws_pams_report_prd.DTP_PAMS_prod_prod_common_config h1 on h.age_group=h1.item and h1.sub_func='AGE_GROUP'  and h1.ds=100031
               left join rws_pams_report_prd.DTP_PAMS_prod_prod_common_config h1
                         on case when h.plu_code like '%PKG%' then h3.age_group else h.age_group end = h1.item and
                            h1.sub_func = 'AGE_GROUP' and h1.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_prod_prod_config_booking_category h4
                         on h.theme_park = h4.BOOKING_CATEGORY_CODE
                             and h4.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_prod_prod_config_booking_category h5
                         on h3.theme_park = h5.BOOKING_CATEGORY_CODE
                             and h5.ds = 100031
               left join rws_pams_report_prd.temp_pams_order_json_decode j1
                         on i4.sub_order_prod_spec_id = j1.sub_order_prod_spec_id and h3.plu_code = j1.pluCode
               left join rws_pams_report_prd.temp_pams_order_validdate_json_decode j2
                         on i8.sub_order_prod_spec_id = j2.sub_order_prod_spec_id and
                            case when j1.visualid is null then i.spec_value else j1.visualid end = j2.visualid
               left join (select distinct k2.commodity_spec_id,
                                          k.order_no,
                                          k2.commission_fee_amount,
                                          k2.commodity_inst_id,
                                          k2.commission_tax_amount
                          from rws_pams_report_prd.DTP_PAMS_agent_agent_commission_order k,
                               rws_pams_report_prd.DTP_PAMS_agent_agent_commission_fee k1,
                               rws_pams_report_prd.DTP_PAMS_agent_agent_commission_fee_commodity k2
                          where k.order_no = k1.order_no
                            and k1.fee_id = k2.fee_id
                            and k1.commission_status = 'Fixed_Complete'
                            and k.ds = 100031
                            and k1.ds = 100031
                            and k2.ds = 100031) k3 on k3.order_no =
                                                      a.order_no --and k3.commodity_spec_id=h.plu_code and i.spec_value=k3.commodity_inst_id
          and k3.commodity_spec_id = case when h.plu_code like '%PKG%' then j1.pluCode else h.plu_code end
          and case when h.plu_code like '%PKG%' then j1.visualid else i.spec_value end = k3.commodity_inst_id
               left join (select distinct a.external_order_no, c.card_type
                          from rws_pams_report_prd.DTP_PAMS_paymt_payment_order a,
                               rws_pams_report_prd.DTP_PAMS_paymt_payment_mpgs_trans_record b,
                               rws_pams_report_prd.DTP_PAMS_paymt_payment_gateway_config c
                          where a.id = b.payment_order_id
                            and b.payment_gateway_id = c.id
                            and a.ds = 100031
                            and b.ds = 100031
                            and c.ds = 100031) l on l.external_order_no = a.order_no
      where ((a.trans_type in ('booking') and a.trans_status in ('Complete', 'ArchiveFailed')) or
             (a.trans_type in ('revalidation', 'return revalidation') and
              a.trans_status in ('Complete', 'ArchiveFailed')))
        and a.trans_channel = 'Pams'
        and a.ds = 100031
        and j.ds = 100031
        and h.ds = 100031


      union all


      select distinct 'PAMS'                                                                  Source,
                      a.trans_channel                                                         Sales_Channel,
                      a.update_time                                                           Transaction_Date,
                      a.trans_month,
                      e1.category,
                      e3.dict_name                                                            category_name,
                      e1.customer_group                                                       Category_Type,
                      e2.dict_name                                                            Customer_Group,
                      e1.company_name                                                         Customer_Name,
                      e.main_ta_id,
                      case
                          when a.payment_mode = 'eWallet' then g3.peoplesoft_ewallet_id
                          when a.payment_mode = 'AR' then g3.peoplesoft_ar_account_id
                          else null end                                                       source_account_book_id,
                      h.theme_park,
                      case when h.plu_code like '%PKG%' then h3.plu_code else h.plu_code end  plu,
                      case when h.plu_code like '%PKG%' then h3.plu_desc else h.plu_desc end  plu_des,
                      j.offer_identifier,
                      j.offer_description,
                      h.ticket_type,
                      '',
                      a.order_no,
                      b2.galaxy_no,
                      g1.ta_reference_no,
                      a.payment_mode,
                      d.delivery_total_amount,
-- d.delivery_total_amount-(0.13*d.qty) unit_price,
-- 0.13*d.qty unit_price2,
                      d.delivery_total_amount -
                      (round(h.unit_price * h.gst * 0.01 / (1 + h.gst * 0.01), 2) * d.qty) as unit_price,
                      round(h.unit_price * h.gst * 0.01 / (1 + h.gst * 0.01), 2) * d.qty   as unit_price2,
                      case
                          when h3.gst = '0.00' and h.plu_code like '%PKG%' then 'Nil'
                          when h.plu_code like '%PKG%' then concat(int(round(h3.gst,0)),'%')
                          when h.gst = '0.00' then 'Nil'
                          else concat(int(round(h.gst,0)),'%') end                            GST_Rate,

                      null,
                      null,
                      '',
                      cast(d.qty as string)                                                   quantity,
                      '',
                      '',
                      '',
                      'Boca Fee',
                      e.main_ta_id                                                            ta,
                      getdate(),
                      getdate(),
                      case when h.plu_code like '%PKG%' then h.plu_code else null end         pkgplu,
                      case when h.plu_code like '%PKG%' then h.plu_desc else null end         pkgplu_des,
                      case
                          when a.payment_mode in ('eWallet', 'AR') then a.payment_mode
                          else
                              l.card_type end                                                 Settlement_Type,
                      case
                          when a.trans_status = 'Complete' or a.trans_status = 'Void' or a.trans_status = 'Cancelled'
                              then 'Successful'
                          else 'Unsuccessful' end                                             transaction_status,
                      case
                          when a.trans_status = 'Complete' or a.trans_status = 'Confirmed' then 'Confirmed'
                          else
                              a.trans_status end                                              trans_status,
                      '',
                      d.delivery_unit_amount                                                  offer_price,
                      '',
                      null,
                      null,
                      null
      from rws_pams_report_prd.DTP_PAMS_trans_trans_order a
               join (select sub_order_prod_id, order_no, offer_no, offer_id, count(1) product_qty
                     from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT
                     where offer_type = 'Attraction'
                       and ds = 100031
                     group by sub_order_prod_id, order_no, offer_no, offer_id) b on a.order_no = b.order_no
               join rws_pams_report_prd.DTP_PAMS_prod_prod_offer_profile j on j.offer_no = b.offer_no and j.ds = 100031
               left join (select order_no, WM_CONCAT(',', spec_value) galaxy_no
                          from (select distinct order_no, spec_value
                                from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                                where spec_name = 'RwsReferenceNo'
                                  and ds = 100031) b
                          group by order_no) b2 on a.order_no = b2.order_no
               join (select b.order_no,
                            to1.offer_no,
                            b.coba_plu,
                            b.delivery_unit_amount,
                            sum(b.delivery_total_amount) delivery_total_amount,
                            sum(b.delivery_count)        qty
                     from rws_pams_report_prd.DTP_PAMS_trans_trans_order a
                              left join rws_pams_report_prd.DTP_PAMS_trans_trans_order_delivery b
                                        on a.order_no = b.order_no and b.delivery_mode = 'BOCA' and b.ds = 100031 and
                                           b.coba_plu is not null and b.delivery_unit_amount is not null and
                                           b.delivery_count is not null and b.delivery_total_amount is not null
                              join rws_pams_report_prd.DTP_PAMS_trans_trans_order_offer to1
                                   on b.offer_id = to1.offer_id and to1.ds = 100031
                     where a.trans_status = 'Complete'
                       and a.trans_type = 'booking'
                       and a.trans_channel = 'Pams'
                       and a.ds = 100031
                     group by b.order_no, to1.offer_no, b.coba_plu, b.delivery_unit_amount) d
                    on d.order_no = a.order_no and j.offer_no = d.offer_no
               left join (select reference_no, ta_reference_no, account_book_id, account_id
                          from rws_pams_report_prd.DTP_PAMS_agent_account_book_flow
                          where tran_type = 'BOOKING_ORDER'
                            and ds = 100031) g1 on g1.reference_no = a.order_no
          --left join rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_TA_MAPPING g3 on g1.account_id=g3.account_id and g3.ds=100031 and g3.status = 0
               join rws_pams_report_prd.DTP_PAMS_trans_trans_order_customer e
                    on a.order_no = e.order_no and e.sub_order_product_id = 0 and e.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_TA_MAPPING g3
                         on e.main_ta_id = g3.ta_id and g3.ds = 100031 and g3.status = 0
               join rws_pams_report_prd.DTP_PAMS_agent_agent_ta_company_info e1
                    on e1.ta_id = e.main_ta_id and e1.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_agent_agent_dictionary e2
                         on e2.dict_type = '1004' and e2.dict_id = e1.customer_group and e2.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_agent_agent_dictionary e3
                         on e3.dict_sub_type = '1004' and e3.DICT_ID = e1.category and e3.ds = 100031
               join rws_pams_report_prd.DTP_PAMS_prod_prod_galaxy_plu_basic h
                    on h.plu_code = d.coba_plu and h.ds = 100031
          --left join rws_pams_report_prd.DTP_PAMS_prod_prod_galaxy_sub_item_plu h3 on h.plu_code=h3.PACKAGE_PLU_CODE and h3.ds=100031
               left join (SELECT DISTINCT PACKAGE_PLU_CODE, age_group, theme_park, plu_code, gst, unit_price, plu_desc
                          FROM rws_pams_report_prd.DTP_PAMS_prod_prod_galaxy_sub_item_plu
                          WHERE ds = 100031) h3
                         on h.plu_code = h3.PACKAGE_PLU_CODE
               left join (select a.external_order_no, c.card_type
                          from rws_pams_report_prd.DTP_PAMS_paymt_payment_order a,
                               rws_pams_report_prd.DTP_PAMS_paymt_payment_mpgs_trans_record b,
                               rws_pams_report_prd.DTP_PAMS_paymt_payment_gateway_config c
                          where a.id = b.payment_order_id
                            and b.payment_gateway_id = c.id
                            and a.ds = 100031
                            and b.ds = 100031
                            and c.ds = 100031) l on l.external_order_no = a.order_no
      where a.trans_type = 'booking'
        and a.trans_channel = 'Pams'
        and a.ds = 100031
        and a.trans_status in ('Complete', 'ArchiveFailed')


      union all


      select distinct 'PAMS',
                      a.trans_channel                                                               Sales_Channel,
                      a.update_time                                                                 Transaction_Date,
                      a.trans_month,
                      e1.category,
                      e3.dict_name                                                                  category_name,
                      e1.customer_group                                                             Category_Type,
                      e2.dict_name                                                                  Customer_Group,
                      e1.company_name                                                               Customer_Name,
                      e.main_ta_id,
                      case
                          when a.payment_mode = 'eWallet' then g3.peoplesoft_ewallet_id
                          when a.payment_mode = 'AR' then g3.peoplesoft_ar_account_id
                          else null end                                                             source_account_book_id,
                      case
                          when h.plu_code like '%PKG%' then h3.theme_park
                          else
                              h.theme_park end                                                      name,
                      case when h.plu_code like '%PKG%' then h3.plu_code else h.plu_code end        plu,
                      case when h.plu_code like '%PKG%' then h3.plu_desc else h.plu_desc end        plu_des,
                      j.offer_identifier,
                      j.offer_description,
                      h.ticket_type,
                      h1.item_name                                                                  age_group,
                      a.order_no,
                      b2.galaxy_no,
                      g1.ta_reference_no,
                      a.payment_mode,
                      case
                          when h.plu_code like '%PKG%' then h3.unit_price * nvl(i3.spec_value, 1) * -1
                          else
                              b.unit_price * nvl(i3.spec_value, 1) * -1 end                         unit_price,
                      case
                          when h.plu_code like '%PKG%' then
                              round(h3.unit_price / (1 + nvl(h3.gst, 0) / 100), 2) * nvl(i3.spec_value, 1) * -1
                          else round(b.unit_price / (1 + nvl(h.gst, 0) / 100), 2) * nvl(i3.spec_value, 1) *
                               -1 end                                                               unit_price1,
                      case
                          when h.plu_code like '%PKG%' then
                              (h3.unit_price - round(h3.unit_price / (1 + nvl(h3.gst, 0) / 100), 2)) *
                              nvl(i3.spec_value, 1) * -1
                          else (b.unit_price - round(b.unit_price / (1 + nvl(h.gst, 0) / 100), 2)) *
                               nvl(i3.spec_value, 1) * -1 end                                       unit_price2,
                      case
                          when h3.gst = '0.00' and h.plu_code like '%PKG%' then 'Nil'
                          when h.plu_code like '%PKG%' then concat(int(round(h3.gst,0)),'%')
                          when h.gst = '0.00' then 'Nil'
                          else concat(int(round(h.gst,0)),'%') end                                  GST_Rate,
                      case
                          when e1.gst_reg_no is not null then
                              k3.commission_fee_amount
                          else k3.commission_tax_amount + k3.commission_fee_amount end              Fixed_Comm_Inc_GST,
                      case
                          when e1.gst_reg_no is not null then
                              case
                                  when h3.gst = '0.00' and h.plu_code like '%PKG%' then k3.commission_fee_amount
                                  when h.plu_code like '%PKG%' then round(
                                          k3.commission_fee_amount / (1 + int (round(h3.gst,0))/100), 2)
                                  when h.gst = '0.00' then k3.commission_fee_amount
                                  else round(k3.commission_fee_amount / (1 + int (round(h.gst,0))/100), 2) end
                          else k3.commission_fee_amount end                                         Fixed_Comm_Exc_GST,
                      case
                          when h.plu_code like '%PKG%' then j1.visualid
                          else
                              i.spec_value end                                                      Ticket_VID,
                      '-1',
                      nvl(b.expire_time, case
                                             when substr(j2.ValidTo, -4, 4) = '0000' then substr(b.expire_time, 1, 10)
                                             else j2.ValidTo end),
                      i2.spec_value                                                                 show_time,
                      '',
                      a.trans_type,
                      e.main_ta_id                                                                  ta,
                      getdate(),
                      getdate(),
                      case when h.plu_code like '%PKG%' then h.plu_code else null end               pkgplu,
                      case when h.plu_code like '%PKG%' then h.plu_desc else null end               pkgplu_des,
                      case
                          when a.payment_mode in ('eWallet', 'AR') then a.payment_mode
                          else
                              l.card_type end                                                       Settlement_Type,
                      case
                          when a.trans_status = 'Complete' or a.trans_status = 'Void' or a.trans_status = 'Cancelled'
                              then 'Successful'
                          else 'Unsuccessful' end                                                   transaction_status,
                      case
                          when a.trans_status = 'Complete' or a.trans_status = 'Confirmed' then 'Confirmed'
                          else
                              a.trans_status end                                                    trans_status,
                      nvl(b.inure_time, case
                                            when substr(j2.validFrom, -4, 4) = '0000' then substr(b.inure_time, 1, 10)
                                            else j2.validFrom end),
                      b.unit_price * -1                                                             offer_price,
                      case
                          when h.plu_code like '%PKG%' then h5.BOOKING_CATEGORY_NAME
                          else
                              h4.BOOKING_CATEGORY_NAME end                                          the_name,
                      case when h.ticket_type = 'Voucher' then i7.group_type else i5.spec_value end choice,
                      i6.spec_value                                                                 choice_qty,
                      case
                          when h.plu_code like '%PKG%' then i.spec_value
                          else
                              null end                                                              pkg_VID
      from rws_pams_report_prd.DTP_PAMS_trans_trans_order a
               join rws_pams_report_prd.dtp_temp_subs_prod_total b on a.order_no = b.order_no
               join rws_pams_report_prd.DTP_PAMS_prod_prod_offer_profile j on j.offer_no = b.offer_no and j.ds = 100031
               left join (select order_no, WM_CONCAT(',', spec_value) galaxy_no
                          from (select distinct order_no, spec_value
                                from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                                where spec_name = 'RwsReferenceNo'
                                  and ds = 100031) b
                          group by order_no) b2 on a.order_no = b2.order_no
               join (select distinct sub_order_prod_spec_id, order_no, product_no, spec_name, spec_value
                     from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                     where spec_name = 'PluCode'
                       and ds = 100031) d on b.order_no = d.order_no and b.product_no = d.product_no
               left join (select sub_order_prod_spec_id, sub_order_prod_id, order_no, product_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'PackageSpec'
                            and ds = 100031) i4 on b.sub_order_prod_id = i4.sub_order_Prod_id
               left join (select sub_order_prod_id, order_no, product_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'VisualId'
                            and ds = 100031) i on b.sub_order_prod_id = i.sub_order_Prod_id
               left join (select sub_order_prod_id, order_no, product_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'SessionTime'
                            and ds = 100031) i2 on b.sub_order_prod_id = i2.sub_order_Prod_id
               left join (select sub_order_prod_id, order_no, product_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'NumOfPaxReal'
                            and ds = 100031) i3 on b.sub_order_prod_id = i3.sub_order_Prod_id
               left join (select offer_id, order_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_trans_trans_order_offer_spec
                          where spec_name = 'AttractionGroupType'
                            and ds = 100031) i5 on b.offer_id = i5.offer_id and a.order_no = i5.order_no
               left join rws_pams_report_prd.DTP_PAMS_prod_prod_offer_detail_group i7
                         on b.offer_no = i7.offer_no and i7.group_name = 'Voucher' and i7.ds = 100031
               left join (select sub_order_prod_id, order_no, product_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'Quantity'
                            and ds = 100031) i6 on b.sub_order_prod_id = i6.sub_order_Prod_id
               left join (select sub_order_prod_spec_id, sub_order_prod_id, order_no, product_no, spec_name, spec_value
                          from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec
                          where spec_name = 'TicketNumOfPax'
                            and ds = 100031) i8 on b.sub_order_prod_id = i8.sub_order_Prod_id
               left join (select reference_no, ta_reference_no, account_book_id, account_id
                          from rws_pams_report_prd.DTP_PAMS_agent_account_book_flow
                          where tran_type = 'REFUND'
                            and ds = 100031) g1 on g1.reference_no = a.order_no
          --left join rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_TA_MAPPING g3 on g1.account_id=g3.account_id and g3.ds=100031 and g3.status = 0
               join rws_pams_report_prd.DTP_PAMS_trans_trans_order_customer e
                    on a.order_no = e.order_no and sub_order_product_id = 0
                        and e.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_TA_MAPPING g3
                         on e.main_ta_id = g3.ta_id and g3.ds = 100031 and g3.status = 0
               join rws_pams_report_prd.DTP_PAMS_agent_agent_ta_company_info e1
                    on e1.ta_id = e.main_ta_id and e1.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_agent_agent_dictionary e2
                         on e2.dict_type = '1004' and e2.dict_id = e1.customer_group and e2.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_agent_agent_dictionary e3
                         on e3.dict_sub_type = '1004' and e3.DICT_ID = e1.category and e3.ds = 100031
               join rws_pams_report_prd.DTP_PAMS_prod_prod_galaxy_plu_basic h
                    on h.plu_code = d.spec_value and h.ds = 100031
          --left join  rws_pams_report_prd.DTP_PAMS_prod_prod_galaxy_sub_item_plu h3 on h.plu_code=h3.PACKAGE_PLU_CODE and h3.ds=100031
               left join (SELECT DISTINCT PACKAGE_PLU_CODE, age_group, theme_park, plu_code, gst, unit_price, plu_desc
                          FROM rws_pams_report_prd.DTP_PAMS_prod_prod_galaxy_sub_item_plu
                          WHERE ds = 100031) h3
                         on h.plu_code = h3.PACKAGE_PLU_CODE
          --left join rws_pams_report_prd.DTP_PAMS_prod_prod_common_config h1 on h.age_group=h1.item and h1.sub_func='AGE_GROUP'    and  h1.ds=100031
               left join rws_pams_report_prd.DTP_PAMS_prod_prod_common_config h1
                         on case when h.plu_code like '%PKG%' then h3.age_group else h.age_group end = h1.item and
                            h1.sub_func = 'AGE_GROUP' and h1.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_prod_prod_config_booking_category h4
                         on h.theme_park = h4.BOOKING_CATEGORY_CODE
                             and h4.ds = 100031
               left join rws_pams_report_prd.DTP_PAMS_prod_prod_config_booking_category h5
                         on h3.theme_park = h5.BOOKING_CATEGORY_CODE
                             and h5.ds = 100031
               left join rws_pams_report_prd.temp_pams_order_json_decode j1
                         on i4.sub_order_prod_spec_id = j1.sub_order_prod_spec_id and h3.plu_code = j1.pluCode
               left join rws_pams_report_prd.temp_pams_order_validdate_json_decode j2
                         on i8.sub_order_prod_spec_id = j2.sub_order_prod_spec_id and
                            case when j1.visualid is null then i.spec_value else j1.visualid end = j2.visualid
               left join (select distinct k2.commodity_spec_id,
                                          k.transaction_no,
                                          k2.commission_fee_amount,
                                          k2.commodity_inst_id,
                                          k2.commission_tax_amount
                          from rws_pams_report_prd.DTP_PAMS_agent_agent_commission_order k,
                               rws_pams_report_prd.DTP_PAMS_agent_agent_commission_fee k1,
                               rws_pams_report_prd.DTP_PAMS_agent_agent_commission_fee_commodity k2
                          where k.order_no = k1.order_no
                            and k1.fee_id = k2.fee_id
                            and k1.commission_status = 'Fixed_Refund'
                            and k.ds = 100031
                            and k2.ds = 100031
                            and k1.ds = 100031) k3 on k3.transaction_no = a.order_no
          --and k3.commodity_spec_id=h.plu_code and i.spec_value=k3.commodity_inst_id
          and k3.commodity_spec_id = case when h.plu_code like '%PKG%' then j1.pluCode else h.plu_code end
          and case when h.plu_code like '%PKG%' then j1.visualid else i.spec_value end = k3.commodity_inst_id
               left join (select distinct a.external_order_no, c.card_type
                          from rws_pams_report_prd.DTP_PAMS_paymt_payment_order a,
                               rws_pams_report_prd.DTP_PAMS_paymt_payment_mpgs_trans_record b,
                               rws_pams_report_prd.DTP_PAMS_paymt_payment_gateway_config c
                          where a.id = b.payment_order_id
                            and b.payment_gateway_id = c.id
                            and a.ds = 100031
                            and b.ds = 100031
                            and c.ds = 100031) l on l.external_order_no = a.relation_order_no
      where a.trans_type in ('refund')
        and a.trans_channel = 'Pams'
        and a.ds = 100031
        and a.trans_status in ('Complete', 'ArchiveFailed')

-- 2021-03-29 upd. 客户报表需求，refund的订单不退boca fee，业务侧有0的boca fee记录，在报表中过滤。
-- union all


-- select distinct
--  'PAMS' Source,a.trans_channel Sales_Channel,a.update_time Transaction_Date,a.trans_month,
-- e1.category,
-- e3.dict_name category_name,
-- e1.customer_group Category_Type,
-- e2.dict_name Customer_Group,
-- e1.company_name Customer_Name,
-- e.main_ta_id,case when a.payment_mode='eWallet' then g3.peoplesoft_ewallet_id
-- when a.payment_mode='AR' then g3.peoplesoft_ar_account_id else null end source_account_book_id ,h.theme_park,
-- case when h.plu_code like '%PKG%' then h3.plu_code else h.plu_code end plu,
-- case when h.plu_code like '%PKG%' then h3.plu_desc else h.plu_desc end plu_des,j.offer_identifier,
-- j.offer_description,h.ticket_type,'' ,a.order_no ,b2.galaxy_no ,g1.ta_reference_no ,
-- a.payment_mode ,
-- d.delivery_total_amount ,
-- -- d.delivery_total_amount-(0.13*d.qty) unit_price,
-- -- 0.13*d.qty unit_price2,
-- d.delivery_total_amount - ( round(h.unit_price * h.gst * 0.01 / ( 1 + h.gst * 0.01 ) ,2) * d.qty ) as unit_price,
-- round(h.unit_price * h.gst * 0.01 / ( 1 + h.gst * 0.01 ) ,2) * d.qty as unit_price2,
-- case  when  h3.gst='0.00' and  h.plu_code like '%PKG%' then 'Nil'
--  when h.plu_code like '%PKG%' then  concat(int(round(h3.gst,0)),'%')
--  when h.gst='0.00' then 'Nil' else concat(int(round(h.gst,0)),'%') end GST_Rate,

-- null ,null ,'' ,'-'||cast (d.qty as string) quantity,
-- '' ,
-- '' ,
-- '' ,
-- 'Boca Fee', e.main_ta_id ta,
-- getdate(),
-- getdate(),
-- case when h.plu_code like '%PKG%' then h.plu_code else null end pkgplu,
-- case when h.plu_code like '%PKG%' then h.plu_desc else null end pkgplu_des,
-- case when a.payment_mode in('eWallet','AR') then a.payment_mode else
-- l.card_type end Settlement_Type,
-- case when a.trans_status='Complete' or a.trans_status='Void' or a.trans_status='Cancelled'
-- then 'Successful' else 'Unsuccessful' end transaction_status,
-- case when a.trans_status='Complete' or a.trans_status='Confirmed' then 'Confirmed' else
-- a.trans_status end trans_status,'',d.delivery_unit_amount offer_price,'',null,null,null
-- from  rws_pams_report_prd.DTP_PAMS_trans_trans_order a
-- 	join (select  sub_order_prod_id,order_no,offer_no,offer_id,count(1) product_qty
-- 		from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT where offer_type='Attraction' and ds=100031
--         group by sub_order_prod_id,order_no,offer_no,offer_id) b   on a.order_no=b.order_no
-- 	join  rws_pams_report_prd.DTP_PAMS_prod_prod_offer_profile j on j.offer_no=b.offer_no and j.ds=100031
-- 	left join (select  order_no,WM_CONCAT(',', spec_value) galaxy_no
-- 		from (select distinct order_no,spec_value from rws_pams_report_prd.DTP_PAMS_TRANS_TRANS_SUB_ORDER_PRODUCT_spec where spec_name='RwsReferenceNo' and ds=100031) b group by order_no) b2 on a.order_no=b2.order_no
-- 	join (select b.order_no,to1.offer_no,b.coba_plu,b.delivery_unit_amount,sum(b.delivery_total_amount)delivery_total_amount,sum(b.delivery_count) qty from rws_pams_report_prd.DTP_PAMS_trans_trans_order a
-- 		left join rws_pams_report_prd.DTP_PAMS_trans_trans_order_delivery b on a.order_no=b.order_no and b.delivery_mode='BOCA' and b.ds=100031 and b.coba_plu is not null and b.delivery_unit_amount is not null and b.delivery_count is not null and b.delivery_total_amount is not null
-- 		join rws_pams_report_prd.DTP_PAMS_trans_trans_order_offer to1 on b.offer_id=to1.offer_id and to1.ds=100031
-- 		where a.trans_status='Complete' and a.trans_type ='refund' and a.trans_channel='Pams' and a.ds=100031 group by b.order_no,to1.offer_no,b.coba_plu,b.delivery_unit_amount) d on d.order_no=a.order_no and j.offer_no=d.offer_no
-- 	left join (select reference_no,ta_reference_no,account_book_id,account_id
-- 		from rws_pams_report_prd.DTP_PAMS_agent_account_book_flow where tran_type ='REFUND' and ds=100031) g1 on g1.reference_no=a.order_no
-- 	--left join rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_TA_MAPPING g3 on g1.account_id=g3.account_id and g3.ds=100031 and g3.status = 0
-- 	join rws_pams_report_prd.DTP_PAMS_trans_trans_order_customer e on a.order_no=e.order_no and e.sub_order_product_id=0  and e.ds=100031
--     left join rws_pams_report_prd.DTP_PAMS_AGENT_AGENT_TA_MAPPING g3 on e.main_ta_id = g3.ta_id and g3.ds=100031 and g3.status = 0
-- 	join rws_pams_report_prd.DTP_PAMS_agent_agent_ta_company_info e1 on e1.ta_id=e.main_ta_id and e1.ds=100031
-- 	left join rws_pams_report_prd.DTP_PAMS_agent_agent_dictionary e2 on e2.dict_type='1004' and e2.dict_id=e1.customer_group and e2.ds=100031
--     left join rws_pams_report_prd.DTP_PAMS_agent_agent_dictionary e3 on e3.dict_sub_type='1004' and e3.DICT_ID=e1.category and e3.ds=100031
-- 	join rws_pams_report_prd.DTP_PAMS_prod_prod_galaxy_plu_basic h on h.plu_code=d.coba_plu and h.ds=100031
--     left join rws_pams_report_prd.DTP_PAMS_prod_prod_galaxy_sub_item_plu h3 on h.plu_code=h3.PACKAGE_PLU_CODE and h3.ds=100031
--     left join (select a.external_order_no,c.card_type from rws_pams_report_prd.DTP_PAMS_paymt_payment_order a,rws_pams_report_prd.DTP_PAMS_paymt_payment_mpgs_trans_record b,rws_pams_report_prd.DTP_PAMS_paymt_payment_gateway_config c
-- 		where a.id=b.payment_order_id
-- 			and b.payment_gateway_id=c.id
-- 			 and a.ds=100031 and b.ds=100031 and c.ds=100031) l on l.external_order_no=a.relation_order_no
-- where   a.trans_type ='refund' and a.trans_channel='Pams' and a.ds=100031 and a.trans_status in('Complete','ArchiveFailed')

     ) a;



insert
overwrite table rws_pams_report_prd.dtp_temp_offer_price_record
select distinct pams_order_no, offer_code, choice_qty, ticket_price_inc_gst
from rws_pams_report_prd.dws_Attraction_Transaction_Report_temp
where choice_type = 'Fixed';

insert
overwrite table rws_pams_report_prd.dtp_temp_offer_price
select b.order_no, b.offer_id, sum(b.offer_price * b.choice_qty)
from rws_pams_report_prd.dtp_temp_offer_price_record b
group by b.order_no, b.offer_id;


insert
overwrite table rws_pams_report_prd.dtp_temp_offer_config_choice
select b.pams_order_no, b.offer_code, count(b.choice_type) qty
from (select distinct pams_order_no, offer_code, choice_type
      from rws_pams_report_prd.dws_Attraction_Transaction_Report_temp) b
group by b.pams_order_no, b.offer_code;

insert
overwrite table rws_pams_report_prd.dws_attraction_transaction_report partition(ds=100031)
select t.source
     , t.sales_channel
     , NULLIF(t.transaction_date, '')
     , t.transaction_month
     , t.category_type
     , t.category_name
     , t.customer_group
     , t.customer_group_name
     , t.customer_name
     , t.pams_customer_id
     , t.people_soft_customer_id
     , t.theme_park
     , t.plu_code
     , t.plu_description
     , t.offer_code
     , t.offer_description
     , t.ticket_type
     , t.age_group
     , t.pams_order_no
     , t.galaxy_order_no
     , t.ta_reference_no

     , case
           when t.payment_type = 'eWallet'
               then 'Prepayment'
           else t.payment_type end    payment_type

     , t.ticket_price_inc_gst
     , t.ticket_price_exc_gst
     , t.gst_amount
     , t.gst_rate
     , t.fixed_comm_inc_gst
     , t.fixed_comm_exc_gst
     , t.ticket_vid
     , t.quantity
     , NULLIF(t.ticket_end_date, '')
     , NULLIF(t.show_time, '')
     , NULLIF(t.ticket_usage, '')
     , t.transaction_type
     , t.main_ta_id
     , NULLIF(t.create_time, '')
     , NULLIF(t.update_time, '')
     , t.package_plu_code
     , t.package_plu_description

     , case
           when t.settlement_type = 'eWallet'
               then 'Prepayment'
           else t.settlement_type end settlement_type

     , t.transaction_status
     , t.order_status
     , NULLIF(t.ticket_start_date, '')
     , case
           when t.transaction_type = 'Boca Fee' then t.offer_price
           when t.choice_type <> 'Fixed' then t.offer_price + nvl(a.offer_price, 0)
           when t.choice_type = 'Fixed' and t.ticket_type = 'Voucher' and b.qty > 1 then 0
           else a.offer_price end     offer_price
     , t.theme_park_name
     , t.pkg_vid
from rws_pams_report_prd.dws_Attraction_Transaction_Report_temp t
         left join rws_pams_report_prd.dtp_temp_offer_price a
                   on t.pams_order_no = a.order_no and t.offer_code = a.offer_id
         left join rws_pams_report_prd.dtp_temp_offer_config_choice b
                   on t.pams_order_no = b.order_no and t.offer_code = b.offer_id
;
