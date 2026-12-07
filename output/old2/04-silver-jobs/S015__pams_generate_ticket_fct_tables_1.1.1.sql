-- ---------------------------------------------------------------------------
-- key      : S015
-- job      : pams_generate_ticket_fct_tables_1.1.1
-- layer    : silver
-- variant  : legacy
-- target(s): parms.silver_job_sit_pams_agent_commission_fee_amount_refund_tmp, parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp, parms.silver_job_sit_fct_trans_sub_order_product_tmp, parms.silver_job_sit_fct_trans_sub_order_product_tmp2, parms.silver_job_sit_fct_trans_sub_order_product_di, parms.silver_job_sit_fct_agent_commission_fee_commodity_di, parms.silver_job_sit_fct_trans_order_offer_di, parms.silver_job_sit_fct_trans_sub_order_product_fee_di, parms.silver_job_sit_dws_boca_fee_tmp, parms.silver_job_sit_dws_boca_fee_tmp2, parms.silver_job_sit_dws_calculate_offer_qty_price_tmp, parms.silver_job_sit_dws_calculate_offer_qty_price_tmp2, parms.silver_job_sit_dws_calculate_offer_qty_price_tmp3
-- baseline : toolkit/_baseline/prd_dataworks/pams_generate_ticket_fct_tables_1.1.1.sql
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'dropped_ddl': 13, 'pipes': 0, 'decode': 9, 'decode_left': 0, 'wm_concat': 2, 'decimal': 1, 'hints': 0, 'nvl': 15, 'datefunc': 27, 'trunc': 0, 'star': 2}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_pams_agent_commission_fee_amount_refund_tmp: 9 列 1:1; silver_job_sit_pams_agent_get_order_gst_rate_tmp: 5 列 1:1; silver_job_sit_fct_trans_sub_order_product_tmp: 列数不匹配 n=103 契约=110(期望 110)，跳过; silver_job_sit_fct_trans_sub_order_product_tmp2: 3 列 1:1; silver_job_sit_fct_trans_sub_order_product_di: 111 列 1:1; silver_job_sit_fct_agent_commission_fee_commodity_di: 列数不匹配 n=15 契约=18(期望 18)，跳过
CREATE OR REPLACE TABLE parms.silver_job_sit_pams_agent_commission_fee_amount_refund_tmp USING DELTA AS
SELECT
  distinct trans.order_no AS `order_no`,
  trans.trans_type AS `trans_type`,
  trans.relation_order_no AS `relation_order_no`,
  agent.commission_fee_amount AS `commission_fee_amount`,
  agent.commission_tax_amount AS `commission_tax_amount`,
  agent.commission_status_time AS `commission_status_time`,
  agent.commission_status AS `commission_status`,
  agent.commission_type AS `commission_type`,
  agent.fee_id AS `fee_id`
FROM (SELECT tor.order_no
           , tor.trans_type
           , tor.relation_order_no
           , tsops.spec_value
      FROM parms.silver_job_sit_correct_trans_order tor
         , bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec tsops
      WHERE tor.order_no = tsops.order_no
        AND tsops.spec_name IN ('VisualId', 'PackageSpec')
        AND tor.trans_type = 'refund' ) trans
   , (SELECT af.order_no
           , acfc.commodity_inst_id
           , af.commission_fee_amount
           , af.commission_tax_amount
           , af.commission_status_time
           , af.commission_status
           , af.commission_type
           , af.fee_id
           
      FROM parms.silver_job_sit_dtp_pams_agent_agent_commission_fee af
         , pams.bronze_raw_rwsdb_sit_agent__agent_commission_fee_commodity acfc
      WHERE af.fee_id = acfc.fee_id
        AND af.commission_status = 'Fixed_Refund' ) agent
WHERE trans.relation_order_no = agent.order_no
  and (
    agent.commodity_inst_id = trans.spec_value
        OR trans.spec_value LIKE concat('%', agent.commodity_inst_id, '%')
    );

CREATE OR REPLACE TABLE parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp USING DELTA AS
SELECT
  aa1.order_No AS `order_no`,
  aa1.create_time AS `create_time`,
  aa1.item_value AS `gst_rate`,
  aa1.start_time AS `start_time`,
  aa1.end_time AS `end_time`
FROM (SELECT b1.order_No,
             b1.create_time,
             b2.item_value,
             b2.start_time,
             b2.end_time
      FROM (SELECT a1.order_no,
                   MAX(
                           CASE
                               WHEN length(a2.relation_order_no) > 0 THEN a2.trans_time
                               ELSE a1.create_time
                               END
                   ) create_time
            FROM (select `sub_order_prod_id`, `parent_sub_order_prod_id`, `offer_id`, `order_no`, `sub_order_no`, `offer_type`, `offer_no`, `product_no`, `product_type`, `product_name`, `product_qty`, `product_chanel`, `product_basic_price`, `origin_price`, `trans_month`, `inure_time`, `comments`, `expire_time`, `create_time`, `product_mark` from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product
                  ) a1
                     LEFT JOIN (SELECT a.order_no,
                                       a.relation_order_no,
                                       MAX(b.trans_time) trans_time
                                FROM (select relation_order_no,
                                             order_no
                                      from parms.silver_job_sit_correct_trans_order
                                      ) a
                                         INNER JOIN (select order_no,
                                                            trans_time
                                                     from parms.silver_job_sit_correct_trans_order
                                                     ) b ON a.relation_order_no = b.order_no
                                GROUP BY a.order_no,
                                         a.relation_order_no) a2 ON a1.order_no = a2.order_no GROUP BY a1.order_no) b1
               INNER JOIN (SELECT item_value,
                                  start_time,
                                  end_time
                           FROM bme.bronze_raw_bme_product_migration_test__prod_common_config
                           WHERE SUB_FUNC = 'GST_RATE_CONFIG'
                             AND SUB_FUN_NAME = 'GST Rate Config' ) b2 ON 1 = 1) aa1
WHERE aa1.create_time >= aa1.start_time
  AND aa1.create_time < aa1.end_time;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_trans_sub_order_product_tmp USING DELTA AS
select a.sub_order_prod_id
     , a.offer_id
     , a.order_no
     , a.offer_no
     , case
           when h11.spec_value is not null 
               then CASE WHEN h11_json.originprice = '' THEN '0' ELSE h11_json.originprice END
           else a.product_basic_price
    end                                                                     as product_basic_price
     , case
           when h11.spec_value is not null 
               then CASE WHEN h11_json.originprice = '' THEN '0' ELSE h11_json.originprice END
           else a.origin_price
    end                                                                     as origin_price
     , a.inure_time
     , a.product_type
     , case
           when h11.spec_value is not null 
               then 
               coalesce(CASE WHEN h11_json.qty = '' THEN '1' ELSE h11_json.qty END, 1)
           else a.product_qty
    end                                                                     as product_qty
     , b.tax_rate
     , case
           when h11.spec_value is not null 
               then CASE WHEN h11_json.originprice = '' THEN '0' ELSE h11_json.originprice END
           else b.fee_net_amount
    end                                                                     as fee_net_amount
     , case
           when h11.spec_value is not null and h11_json.tax_amount is not null
               then round(h11_json.tax_amount, 2)
           when h11.spec_value is not null
               then round(
                   (CASE WHEN h11_json.originprice = '' THEN '0' ELSE h11_json.originprice END
                       /
                    case
                        when b.fee_net_amount = 0
                            then 1
                        else b.fee_net_amount
                        end)
                       * b.tax_amount
               , 2
                    ) 
           else b.tax_amount
    end                                                                     as tax_amount
     , c.trans_type
     , c.trans_channel
     , c.trans_status
     , coalesce(j.status_time, c.trans_time)                                     as trans_time
     , case
           when h11.spec_value is not null 
               then CASE WHEN h11_json.originprice = '' THEN '0' ELSE h11_json.originprice END
           else c.trans_fee
    end                                                                     as trans_fee
     , case
           when h11.spec_value is not null 
               then CASE WHEN h11_json.originprice = '' THEN '0' ELSE h11_json.originprice END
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
           when coalesce(j.account_book_type, j2.account_book_type) = 'AR_CREDIT'
               then coalesce(coalesce(j.SOURCE_ACCOUNT_BOOK_ID, j2.SOURCE_ACCOUNT_BOOK_ID), f.peoplesoft_ar_account_id)
           else null
    end                                                                     as peoplesoft_ar_account_id
     , case
           when coalesce(j.account_book_type, j2.account_book_type) = 'E_WALLET'
               then coalesce(coalesce(j.SOURCE_ACCOUNT_BOOK_ID, j2.SOURCE_ACCOUNT_BOOK_ID), f.peoplesoft_ewallet_id)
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
           when h11.spec_value is not null 
               then h11_json.plucode
           else h1.spec_value
    end                                                                     as PluCode
     , h2.spec_value                                                        as RwsReferenceNo
     , case
           when h11.spec_value is not null and h11_pludesc.plu_desc is not null 
               then h11_pludesc.plu_desc
           when h11.spec_value is not null and h11_pludesc_vgs.plu_desc is not null 
               then h11_pludesc_vgs.plu_desc
           else h3.spec_value
    end                                                                     as PluDescription
     , case
           when h11.spec_value is not null 
               then h11_json.themeparkcode
           else h4.spec_value
    end                                                                     as Park
     , h5.spec_value                                                        as SessionTime
     , case
           when h11.spec_value is not null 
               then h11_json.agegroup
           else h6.spec_value
    end                                                                     as AgeGroup
     , case
           when h11.spec_value is not null 
               then h11_json.visualid
           else h7.spec_value
    end                                                                     as VisualId
     , h8.spec_value                                                        as VisitDate
     , case
           when h11.spec_value is not null 
               then h11_json.admission
           else h9.spec_value
    end                                                                     as Admission
     , case
           when h11.spec_value is not null 
               then h11_json.tickettype
           else h10.spec_value
    end                                                                     as TicketType
     , h11.spec_value                                                       as PackageSpec
     , case
           when h11.spec_value is not null 
               then 
               w.booking_category_name
           else h12.spec_value
    end                                                                     as ParkName
     , h13.spec_value                                                       as NumOfPax
     , h14.spec_value                                                       as NumOfPaxReal
     , h15.spec_value                                                       as Quantity
     , h16.spec_value                                                       as VidRefundGroup
     
     , h17.benefit_voucher_amount                                                                            
     , h17.benefit_voucher_tax                                                                               
     
     
     , case
           when h11.spec_value is not null 
               then case
                        when substr(h20_json.validFrom, -4, 4) = '0000' then substr(a.inure_time, 1, 10)
                        else h20_json.validFrom end
           when h11.spec_value is null and h18.spec_value is null 
               then case when substr(h20_json.validFrom, 5, 1) <> '-' then a.inure_time else h20_json.validFrom end
           else h18.spec_value
    end                                                                     as ValidFrom
     , case
           when h11.spec_value is not null 
               then case
                        when substr(h20_json.validTo, -4, 4) = '0000' then substr(a.inure_time, 1, 10)
                        else h20_json.validTo end
           when h11.spec_value is null and h19.spec_value is null 
               then case when substr(h20_json.validFrom, 5, 1) <> '-' then a.inure_time else h20_json.validTo end
           else h19.spec_value
    end                                                                     as ValidTo
     , i.OFFER_IDENTIFIER
     , i.offer_description
     , coalesce(j.transaction_id, j2.transaction_id)                             as transaction_id
     , coalesce(j.account_book_type, j2.account_book_type)                       as account_book_type
     , coalesce(j.account_book_id, j2.account_book_id)                           as account_book_id
     , coalesce(j.ta_reference_no, j2.ta_reference_no)                           as ta_reference_no
     , coalesce(j.tran_type, j2.tran_type)                                       as tran_type
     , case
           when c.trans_type = 'booking'
               then k.filename
           when c.trans_type = 'refund'
               then k2.filename
           else coalesce(k.filename, k2.filename)
    end                                                                     as filename
     , case
           when c.trans_type = 'booking'
               then k3.filename
           when c.trans_type = 'refund'
               then k4.filename
           else coalesce(k3.filename, k4.filename)
    end                                                                     as invoice_no
     , l.fee_id
     , l.commission_type                                                    as Agent_Commission_Fee_commission_type
     , l.commission_status_time
     , m.DICT_NAME                                                          as DICT_NAME_category_name       
     , m1.DICT_NAME                                                         as DICT_NAME_customer_group_name 
     , m2.DICT_NAME                                                         as DICT_NAME_ta_market_name      
     , n.content_value                                                                                       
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
     , date_format(to_timestamp(lp.spec_value, 'yyyy-MM-dd HH:mm:ss'), 'yyyy-MM-dd') as redressBCInPCC
     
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
     , CASE WHEN u4.spec_value = 'false' THEN 'N' WHEN u4.spec_value = 'true' THEN 'Y' ELSE v.Fixed_com_flag END   as Fixed_com_flag
     
     , v.commission_flag
     , a.product_No
     
from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product a
         left outer join
     (select order_no
           , sub_order_prod_id
           , tax_rate
           , sum(fee_net_amount) as fee_net_amount
           , sum(tax_amount)     as tax_amount
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_fee
      group by order_no
             , sub_order_prod_id
             , tax_rate) b
     on a.order_no = b.order_no
         and a.sub_order_prod_id = b.sub_order_prod_id
         inner join
     parms.silver_job_sit_correct_trans_order c
     on a.order_no = c.order_no left outer join
     (select distinct order_no
                    , ta_id
                    , ta_name
                    , main_ta_id
                    , main_ta_name
                    , country_code
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_customer
      where sub_order_product_id = 0 ) d
     on a.order_no = d.order_no
         left outer join
     bme.bronze_raw_bme_transaction_migration_test__trans_order_offer e
     on a.order_no = e.order_no
         and a.offer_id = e.offer_id left outer join
     pams.bronze_raw_rwsdb_sit_agent__agent_ta_mapping f

     on d.main_ta_id = f.ta_id left outer join
     pams.bronze_raw_rwsdb_sit_agent__agent_ta_company_info g

     on d.main_ta_id = g.ta_id left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'PluCode' ) h1
     on a.order_no = h1.order_no
         and a.sub_order_prod_id = h1.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'RwsReferenceNo' ) h2
     on a.order_no = h2.order_no
         and a.sub_order_prod_id = h2.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'PluDescription' ) h3
     on a.order_no = h3.order_no
         and a.sub_order_prod_id = h3.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'Park' ) h4
     on a.order_no = h4.order_no
         and a.sub_order_prod_id = h4.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'SessionTime' ) h5
     on a.order_no = h5.order_no
         and a.sub_order_prod_id = h5.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'AgeGroup' ) h6
     on a.order_no = h6.order_no
         and a.sub_order_prod_id = h6.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'VisualId' ) h7
     on a.order_no = h7.order_no
         and a.sub_order_prod_id = h7.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'VisitDate' ) h8
     on a.order_no = h8.order_no
         and a.sub_order_prod_id = h8.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'Admission' ) h9
     on a.order_no = h9.order_no
         and a.sub_order_prod_id = h9.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'TicketType' ) h10
     on a.order_no = h10.order_no
         and a.sub_order_prod_id = h10.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_spec_id
                    , sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'PackageSpec' ) h11
     on a.order_no = h11.order_no
         and a.sub_order_prod_id = h11.sub_order_prod_id
         left outer join 
    parms.silver_job_sit_temp_pams_order_json_decode h11_json
                         on a.order_no = h11_json.pams_order_no
                             and h11.sub_order_prod_spec_id = h11_json.sub_order_prod_spec_id
         left outer join
     bme.bronze_raw_bme_product_migration_test__prod_galaxy_plu_basic h11_pludesc
     on h11_json.plucode = h11_pludesc.plu_code left outer join bme.bronze_raw_bme_product_migration_test__ticket_product_detail h11_pludesc_vgs
     on h11_json.plucode = h11_pludesc_vgs.plu_code
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'ParkName' ) h12
     on a.order_no = h12.order_no
         and a.sub_order_prod_id = h12.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'NumOfPax' ) h13
     on a.order_no = h13.order_no
         and a.sub_order_prod_id = h13.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'NumOfPaxReal' ) h14
     on a.order_no = h14.order_no
         and a.sub_order_prod_id = h14.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'Quantity' ) h15
     on a.order_no = h15.order_no
         and a.sub_order_prod_id = h15.sub_order_prod_id
         left outer join
     (select distinct order_no,
                      product_no,
                      sub_order_prod_id,
                      spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'VidRefundGroup' ) h16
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
            from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
            where spec_name = 'VidRefundGroup' ) a
               inner join
           (select order_no,
                   product_no,
                   sub_order_prod_id
            from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
            where spec_name = 'TicketType'
              and spec_value = 'Voucher' ) b
           on a.order_no = b.order_no
               and a.product_no = b.product_no
               and a.sub_order_prod_id = b.sub_order_prod_id
               inner join
           (select order_no,
                   product_no,
                   sub_order_prod_id,
                   fee_net_amount,
                   tax_amount
            from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_fee
            ) c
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
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'ValidFrom' ) h18
     on a.order_no = h18.order_no
         and a.sub_order_prod_id = h18.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'ValidTo' ) h19
     on a.order_no = h19.order_no
         and a.sub_order_prod_id = h19.sub_order_prod_id
         left outer join
     (select distinct sub_order_prod_spec_id
                    , sub_order_prod_id
                    , order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'TicketNumOfPax' ) h20
     on a.order_no = h20.order_no
         and a.sub_order_prod_id = h20.sub_order_prod_id
         left outer join 
    parms.silver_job_sit_temp_pams_order_validdate_json_decode h20_json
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
                                     end) 

         left outer join
     bme.bronze_raw_bme_product_migration_test__prod_offer_profile i
     on a.offer_no = i.offer_no left outer join
     (select REFERENCE_NO
           , transaction_id
           , account_book_type
           , account_book_id
           , ta_reference_no
           , tran_type
           , status_time
           , remark
           , source_account_book_id
      from parms.silver_job_sit_dtp_pams_agent_account_book_flow
      where tran_type in ('COMMISSION_KICK_BACK') ) j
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
      from parms.silver_job_sit_dtp_pams_agent_account_book_flow
      where tran_type in ('COMMISSION_RETURN') ) j2
     on a.order_no = j2.REFERENCE_NO
         left outer join
     (select order_no
           , fee_id
           , commission_type
           , commission_status_time
      from parms.silver_job_sit_dtp_pams_agent_agent_commission_fee
      where commission_type = 'Fixed'
        and commission_status = 'Fixed_Complete' ) l
     on a.order_no = l.order_no
         left outer join
     (select order_no
           , fee_id
           , commission_type
           , commission_status_time
      from parms.silver_job_sit_pams_agent_commission_fee_amount_refund_tmp
      where commission_type = 'Fixed'
        and commission_status = 'Fixed_Refund' ) l2

     on a.order_no = l2.order_no
         left outer join
     (select pams_booking_id
           , transaction_date as spec_value
      from (select pams_booking_id
                 , transaction_date
                 , ROW_NUMBER() OVER(PARTITION BY pams_booking_id
                        ORDER BY transaction_date desc
                        ) RM
            from bme.bronze_raw_bmereport__report_fixed_commission_support a
            where (bci_no like '%R' or pcc_no like '%R') ) t
      where t.rm = 1) lp
     on a.order_no = lp.pams_booking_id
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
           from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
           where substr(a.filename, 1, 3) in ('PCC', 'PFC')
             and substr(a.filename, 1, 4) not in ('PCCN', 'PFCN')
             and (a.type is null or a.type = 'normal') 
              
              
          ) t
     where t.rm = 1) k
                         on j.account_book_id = k.account_book_id
                             and g.ta_id = k.ta_id
                             and case
                                     when lp.spec_value is not null
                                         then date_format(date_add(to_timestamp(l.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                                     else date_format(date_add(to_timestamp(l.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                                     end = substr(k.invoice_date, 1, 10)

         left outer join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_order_gst_rate_tmp
      group by order_No) a1
     on a.order_No = a1.order_no
         left outer join 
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
           from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
           where substr(a.filename, 1, 4) in ('PCCN', 'PFCN')
             and (a.type is null or a.type = 'normal') 
          ) t
     where t.rm = 1) k2
                         on j2.account_book_id = k2.account_book_id
                             and g.ta_id = k2.ta_id

                             and cast(a1.gst_rate as int) = cast(k2.gst_rate as int)
                             and case
                                     when lp.spec_value is not null
                                         then date_format(date_add(to_timestamp(l2.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                                     else date_format(date_add(to_timestamp(l2.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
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
            from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 3) = 'PTU'
              and substr(a.filename, 1, 4) not in ('PTUN')
              and (a.type is null or a.type = 'normal') 
           ) t
      where t.rm = 1) k3
     on j.account_book_id = k3.account_book_id
         and g.ta_id = k3.ta_id
         and case
                 when lp.spec_value is not null
                     then date_format(date_add(to_timestamp(l.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                 else date_format(date_add(to_timestamp(l.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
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
            from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 4) in ('PTCN')
              and (a.type is null or a.type = 'normal') 
           ) t
      where t.rm = 1) k4
     on j2.account_book_id = k4.account_book_id
         and g.ta_id = k4.ta_id
         and case
                 when lp.spec_value is not null
                     then date_format(date_add(to_timestamp(l2.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                 else date_format(date_add(to_timestamp(l2.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                 end = substr(k4.invoice_date, 1, 10)
         left outer join 
    (select DICT_TYPE
          , DICT_SUB_TYPE
          , DICT_ID
          , DICT_NAME
     from pams.bronze_raw_rwsdb_sit_agent__agent_dictionary
     where DICT_SUB_TYPE = 1004) m
                         on g.category = m.DICT_ID
         left outer join
     (select DICT_TYPE
           , DICT_SUB_TYPE
           , DICT_ID
           , DICT_NAME
      from pams.bronze_raw_rwsdb_sit_agent__agent_dictionary
      where DICT_TYPE = 1004) m1
     on g.customer_group = m1.DICT_ID
         and g.category = m1.DICT_SUB_TYPE
         left outer join
     (select DICT_TYPE
           , DICT_SUB_TYPE
           , DICT_ID
           , DICT_NAME
      from pams.bronze_raw_rwsdb_sit_agent__agent_dictionary
      where DICT_SUB_TYPE = 1006) m2
     on g.market = m2.DICT_ID
         left outer join 
    (select RESOURCE_NO
          , content_value
     from (select RESOURCE_NO
                , content_value
                , ROW_NUMBER() OVER(PARTITION BY a.RESOURCE_NO ORDER BY CASE WHEN a.content_language = 'en-us' THEN 'A' ELSE 'B' END,id ASC) RM
           from bme.bronze_raw_bme_product_migration_test__prod_content a
           where RESOURCE_TYPE = 'offer'
             and CONTENT_TYPE = 'longDescription' ) t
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
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_delivery
      ) o
     on case
            when c.trans_type in ('refund', 'booking')
                then a.order_no
            when c.trans_type = 'revalidation'
                then c.relation_order_no
            end = o.order_no

         and e.offer_id = o.offer_id
         left outer join
     (select a.user_code
           , concat_ws(',', sort_array(collect_list(b.role_name))) as role_name_list
           
      from pams.bronze_raw_rwsdb_sit_user__user_user_role a
               inner join
           pams.bronze_raw_rwsdb_sit_user__user_role b
           on a.role_code = b.role_code group by a.user_code
             ) p1
     on c.create_by = p1.user_code
         left outer join
     (select a.user_code
           , concat_ws(',', sort_array(collect_list(b.role_name))) as role_name_list
           
      from pams.bronze_raw_rwsdb_sit_user__user_user_role a
               inner join
           pams.bronze_raw_rwsdb_sit_user__user_role b
           on a.role_code = b.role_code group by a.user_code
             ) p2
     on c.approve_by = p2.user_code
         left outer join
     (select distinct order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_spec
      where spec_name = 'ORDER_SOURCE_CHANNEL' ) q
     on a.order_no = q.order_no
         left outer join
     (select distinct order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_spec
      where spec_name = 'partnersInvoiceNo' ) q2
     on case
            when c.trans_type = 'booking'
                then a.order_no
            when c.trans_type in ('refund', 'revalidation')
                then c.relation_order_no
            end = q2.order_no
         left outer join
     (select distinct payment_order_id
                    , MPGS_ORDER_ID
      from parms.silver_job_sit_correct_paymt_payment_mpgs_trans_record
      ) r
     on cast(r.payment_order_id as string) = c.payment_no
         left outer join
     (select distinct a.ALIAS_ORDER_ID
                    , b.MPGS_ORDER_ID
      from bme.bronze_raw_bmepaymentsit__payment_order a
               inner join
           parms.silver_job_sit_correct_paymt_payment_mpgs_trans_record b
           on a.ID = b.PAYMENT_ORDER_ID ) s
     on GET_JSON_OBJECT(j.Remark, '$.PAYMENT_ORDER_ID') = s.ALIAS_ORDER_ID

         left outer join
     (select distinct item
                    , item_name
      from bme.bronze_raw_bme_product_migration_test__prod_common_config
      where sub_func = 'TICKET_TYPE' ) t
     on h10.spec_value = t.item
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_offer_spec
      where spec_name = 'AttractionGroupType' ) u
     on a.order_no = u.order_no
         and a.offer_id = u.offer_id
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_offer_spec
      where spec_name = 'VoucherOnly' ) u2
     on a.order_no = u2.order_no
         and a.offer_id = u2.offer_id
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_offer_spec
      where spec_name = 'BundleName' ) u3
     on a.order_no = u3.order_no
         and a.offer_id = u3.offer_id
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_offer_spec
      where spec_name = 'fixCommissionFlag' ) u4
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
      from pams.bronze_raw_rwsdb_sit_agent__agent_commission_order_commodity_catalog a
               inner join
           pams.bronze_raw_rwsdb_sit_agent__agent_commission_commodity_catalog b
           on a.commodity_path = b.commodity_path inner join
           pams.bronze_raw_rwsdb_sit_agent__agent_commission_commodity_binding c
           on b.commodity_catalog_id = c.commodity_catalog_id inner join
           pams.bronze_raw_rwsdb_sit_agent__agent_commission_template d
           on c.tpl_id = d.tpl_id
               and d.status = 'Active'
               and d.commission_value is not null left outer join
           pams.bronze_raw_rwsdb_sit_agent__agent_commission_template e
           on c.tpl_id = e.tpl_id
               and e.status = 'Active'
               and e.commission_type = 'Fixed'
               and d.commission_value is not null where a.commodity_type = 'Plu' group by a.order_no) v
     on case
            when c.trans_type = 'booking'
                then a.order_no
            when c.trans_type in ('refund', 'revalidation')
                then c.relation_order_no
            end = v.order_no
         left outer join
     bme.bronze_raw_bme_product_migration_test__prod_config_booking_category w
     on h11_json.themeparkcode = w.booking_category_code ;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_trans_sub_order_product_tmp2 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.vidrefundgroup AS `vidrefundgroup`,
  sum(cast(a.product_basic_price as decimal(38,10)) * 10 / 10) AS `offer_price`
from parms.silver_job_sit_fct_trans_sub_order_product_tmp a

group by a.order_no
       , a.vidrefundgroup
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_trans_sub_order_product_di USING DELTA AS
select
  a.`sub_order_prod_id` AS `sub_order_prod_id`,
  a.`offer_id` AS `offer_id`,
  a.`order_no` AS `order_no`,
  a.`offer_no` AS `offer_no`,
  a.`product_basic_price` AS `product_basic_price`,
  a.`origin_price` AS `origin_price`,
  a.`inure_time` AS `inure_time`,
  a.`product_type` AS `product_type`,
  a.`product_qty` AS `product_qty`,
  a.`tax_rate` AS `tax_rate`,
  a.`fee_net_amount` AS `fee_net_amount`,
  a.`tax_amount` AS `tax_amount`,
  a.`trans_type` AS `trans_type`,
  a.`trans_channel` AS `trans_channel`,
  a.`trans_status` AS `trans_status`,
  a.`trans_time` AS `trans_time`,
  a.`trans_fee` AS `trans_fee`,
  a.`trans_net_fee` AS `trans_net_fee`,
  a.`payment_mode` AS `payment_mode`,
  a.`payment_time` AS `payment_time`,
  a.`create_by` AS `create_by`,
  a.`approve_by` AS `approve_by`,
  a.`relation_order_no` AS `relation_order_no`,
  a.`external_order_no` AS `external_order_no`,
  a.`comments` AS `comments`,
  a.`trans_order_customer_ta_id` AS `trans_order_customer_ta_id`,
  a.`ta_name` AS `ta_name`,
  a.`main_ta_id` AS `main_ta_id`,
  a.`main_ta_name` AS `main_ta_name`,
  a.`country_code` AS `country_code`,
  a.`offer_name` AS `offer_name`,
  a.`offer_qty` AS `offer_qty`,
  a.`offer_basic_price` AS `offer_basic_price`,
  a.`peoplesoft_ar_account_id` AS `peoplesoft_ar_account_id`,
  a.`peoplesoft_ewallet_id` AS `peoplesoft_ewallet_id`,
  a.`agent_ta_mapping_ta_id` AS `agent_ta_mapping_ta_id`,
  a.`ta_id` AS `ta_id`,
  a.`market` AS `market`,
  a.`sales_person` AS `sales_person`,
  a.`company_name` AS `company_name`,
  a.`customer_group` AS `customer_group`,
  a.`category` AS `category`,
  a.`galaxy_customer_id` AS `galaxy_customer_id`,
  a.`gst_reg_no` AS `gst_reg_no`,
  a.`plucode` AS `plucode`,
  a.`rwsreferenceno` AS `rwsreferenceno`,
  a.`pludescription` AS `pludescription`,
  a.`park` AS `park`,
  a.`sessiontime` AS `sessiontime`,
  a.`agegroup` AS `agegroup`,
  a.`visualid` AS `visualid`,
  a.`visitdate` AS `visitdate`,
  a.`admission` AS `admission`,
  a.`tickettype` AS `tickettype`,
  a.`packagespec` AS `packagespec`,
  a.`parkname` AS `parkname`,
  a.`numofpax` AS `numofpax`,
  a.`numofpaxreal` AS `numofpaxreal`,
  a.`quantity` AS `quantity`,
  a.`vidrefundgroup` AS `vidrefundgroup`,
  a.`benefit_voucher_amount` AS `benefit_voucher_amount`,
  a.`benefit_voucher_tax` AS `benefit_voucher_tax`,
  a.`validfrom` AS `validfrom`,
  a.`validto` AS `validto`,
  a.`offer_identifier` AS `offer_identifier`,
  a.`offer_description` AS `offer_description`,
  a.`transaction_id` AS `transaction_id`,
  a.`account_book_type` AS `account_book_type`,
  a.`account_book_id` AS `account_book_id`,
  a.`ta_reference_no` AS `ta_reference_no`,
  a.`tran_type` AS `tran_type`,
  a.`filename` AS `filename`,
  a.`invoice_no` AS `invoice_no`,
  a.`fee_id` AS `fee_id`,
  a.`agent_commission_fee_commission_type` AS `agent_commission_fee_commission_type`,
  a.`commission_status_time` AS `commission_status_time`,
  a.`dict_name_category_name` AS `dict_name_category_name`,
  a.`dict_name_customer_group_name` AS `dict_name_customer_group_name`,
  a.`dict_name_ta_market_name` AS `dict_name_ta_market_name`,
  a.`content_value` AS `content_value`,
  a.`delivery_mode` AS `delivery_mode`,
  a.`reference_no` AS `reference_no`,
  a.`country` AS `country`,
  a.`coba_plu` AS `coba_plu`,
  a.`delivery_unit_amount` AS `delivery_unit_amount`,
  a.`delivery_count` AS `delivery_count`,
  a.`delivery_total_amount` AS `delivery_total_amount`,
  a.`create_by_role_name_list` AS `create_by_role_name_list`,
  a.`approve_by_role_name_list` AS `approve_by_role_name_list`,
  a.`order_source_channel` AS `order_source_channel`,
  a.`partnersinvoiceno` AS `partnersinvoiceno`,
  a.`redressbcinpcc` AS `redressbcinpcc`,
  a.`mpgs_order_id` AS `mpgs_order_id`,
  a.`topup_mpgs_order_id` AS `topup_mpgs_order_id`,
  a.`payment_reference_id` AS `payment_reference_id`,
  a.`item` AS `item`,
  a.`item_name` AS `item_name`,
  a.`attractiongrouptype` AS `attractiongrouptype`,
  a.`voucheronly` AS `voucheronly`,
  a.`bundlename` AS `bundlename`,
  a.`fixed_com_flag` AS `fixed_com_flag`,
  a.`commission_flag` AS `commission_flag`,
  a.`product_no` AS `product_no`,
  a.`has_psft` AS `has_psft`,
  a.`has_sap` AS `has_sap`,
  a.`fin_system_rule` AS `fin_system_rule`,
  a.`sap_ar_account_id` AS `sap_ar_account_id`,
  a.`sap_ewallet_id` AS `sap_ewallet_id`,
  a.`sap_commission_invoice_no` AS `sap_commission_invoice_no`,
  a.`sap_fliptopup_invoice_no` AS `sap_fliptopup_invoice_no`,
  case
           when a.attractiongrouptype = 'Fixed' 
               then a.offer_basic_price
           when a.attractiongrouptype in ('Multiple', 'Single') 
               and (a.NumOfPaxReal is null or a.NumOfPaxReal = '0')
               and a.tickettype <> 'Voucher'
               then b.offer_price
           when a.attractiongrouptype in ('Multiple', 'Single') 
               and (a.NumOfPaxReal is null or a.NumOfPaxReal = '0')
               and a.tickettype = 'Voucher'
               then a.product_basic_price
           when a.NumOfPaxReal is not null and a.NumOfPaxReal > 0 
               then a.product_basic_price
           else a.product_basic_price
    end AS `offer_price`
from parms.silver_job_sit_fct_trans_sub_order_product_tmp a
         left join
     parms.silver_job_sit_fct_trans_sub_order_product_tmp2 b
     on a.order_no = b.order_no
         and a.vidrefundgroup = b.vidrefundgroup ;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_agent_commission_fee_commodity_di USING DELTA AS
select a.fee_id
     , a.order_no
     , a.commodity_inst_id
     , a.commodity_spec_id
     , a.commission_fee_amount                       
     , a.commission_gst_amount commission_tax_amount 
     
     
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
     
from pams.bronze_raw_rwsdb_sit_agent__agent_commission_fee_commodity a
         inner join
     parms.silver_job_sit_dtp_pams_agent_agent_commission_fee b

     on a.fee_id = b.fee_id inner join
     pams.bronze_raw_rwsdb_sit_agent__agent_commission_order_commodity c
     on a.order_no = c.order_no
         and a.commodity_inst_id = c.commodity_inst_id left outer join
     (select order_commodity_id
           , attr_value
      from pams.bronze_raw_rwsdb_sit_agent__agent_commission_order_commodity_attribute
      where attr_name = 'FixedGstSpeedTypeKey' ) d
     on c.order_commodity_id = d.order_commodity_id
         left outer join
     (select order_commodity_id
           , attr_value
      from pams.bronze_raw_rwsdb_sit_agent__agent_commission_order_commodity_attribute
      where attr_name = 'FixedSpeedTypeKey' ) e
     on c.order_commodity_id = e.order_commodity_id
         left outer join
     (select distinct order_no
                    , ta_id
                    , ta_name
                    , main_ta_id
                    , main_ta_name
                    , country_code
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_customer
      where sub_order_product_id = 0 ) f
     on a.order_no = f.order_no
         left outer join
     pams.bronze_raw_rwsdb_sit_agent__agent_ta_company_info g
     on f.main_ta_id = g.ta_id ;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_trans_order_offer_di USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.offer_qty AS `offer_qty`,
  a.offer_basic_price AS `offer_basic_price`,
  b.spec_value AS `attractiongrouptype`,
  c.spec_value AS `numofpax`
from bme.bronze_raw_bme_transaction_migration_test__trans_order_offer a
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_offer_spec
      where spec_name = 'AttractionGroupType' ) b
     on a.order_no = b.order_no
         and a.offer_id = b.offer_id
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_offer_spec
      where spec_name = 'NumOfPax' ) c
     on a.order_no = c.order_no
         and a.offer_id = c.offer_id

;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_trans_sub_order_product_fee_di USING DELTA AS
select
  order_no AS `order_no`,
  sub_order_prod_id AS `sub_order_prod_id`,
  offer_id AS `offer_id`,
  tax_rate AS `tax_rate`,
  fee_net_amount AS `fee_net_amount`,
  tax_amount AS `tax_amount`
from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_fee
;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_boca_fee_tmp USING DELTA AS
select
  distinct a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.delivery_mode AS `delivery_mode`,
  a.reference_no AS `reference_no`,
  a.country AS `country`,
  a.coba_plu AS `coba_plu`,
  a.delivery_unit_amount AS `delivery_unit_amount`,
  a.delivery_count AS `delivery_count`,
  a.delivery_total_amount AS `delivery_total_amount`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.partnersInvoiceNo AS `partnersinvoiceno`,
  a.trans_time AS `trans_time`,
  a.trans_channel AS `trans_channel`,
  a.offer_name AS `offer_name`,
  a.category AS `category`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.customer_group AS `customer_group`,
  a.dict_name_customer_group_name AS `dict_name_customer_group_name`,
  a.company_name AS `company_name`,
  a.account_book_type AS `account_book_type`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.ta_id AS `ta_id`,
  a.ta_name AS `ta_name`,
  a.comments AS `comments`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  case
                    when a.gst_reg_no is null or a.gst_reg_no = ''
                        then 'N'
                    else 'Y'
    end AS `gst_indicator`,
  case
                    when a.category in ('10', '30', '20')
                        then 'Y'
                    else 'N'
    end AS `commissionable_ta`,
  a.trans_type AS `trans_type`,
  a.trans_status AS `trans_status`,
  a.fee_id AS `fee_id`,
  a.payment_mode AS `payment_mode`,
  a.payment_time AS `payment_time`,
  a.account_book_id AS `account_book_id`,
  a.peoplesoft_ar_account_id AS `peoplesoft_ar_account_id`,
  a.peoplesoft_ewallet_id AS `peoplesoft_ewallet_id`,
  a.sales_person AS `sales_person`,
  a.market AS `market`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  c.card_type AS `card_type`,
  a.payment_reference_id AS `payment_reference_id`,
  a.main_ta_id AS `main_ta_id`,
  a.fixed_com_flag AS `fixed_com_flag`,
  a.commission_flag AS `commission_flag`,
  b.plu_desc AS `plu_desc`
from parms.silver_job_sit_fct_trans_sub_order_product_di a
         left outer join
     bme.bronze_raw_bme_product_migration_test__prod_galaxy_plu_basic b
     on a.coba_plu = b.plu_code left outer join
     (select distinct a.external_order_no
                    , c.card_type
      from bme.bronze_raw_bmepaymentsit__payment_order a
               inner join
           bme.bronze_raw_bmepaymentsit__payment_sub_order b
           on a.id = b.payment_order_id inner join
           bme.bronze_raw_bmepaymentsit__payment_gateway_config c
           on b.payment_gateway_id = c.id ) c
     on a.order_no = c.external_order_no

where a.delivery_mode = 'BOCA' ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_boca_fee_tmp2 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  sum(delivery_count) AS `sum_order_delivery_count`,
  sum(delivery_total_amount) AS `sum_order_delivery_total_amount`
from parms.silver_job_sit_dws_boca_fee_tmp a
group by a.order_no
       , a.offer_id
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_calculate_offer_qty_price_tmp USING DELTA AS
select
  t.order_no AS `order_no`,
  t.offer_no AS `offer_no`,
  sum(t.calcu_offer_qty) AS `calcu_offer_qty`,
  t.offer_basic_price AS `calcu_offer_unit_price`
from (select a.order_no,
             a.offer_no,
             a.calcu_offer_qty,
             b.offer_basic_price
      from (select a.order_no,
                   a.offer_no,
                   sum(a.offer_qty) as calcu_offer_qty
            from parms.silver_job_sit_fct_trans_order_offer_di a
            where AttractionGroupType = 'Fixed'
              and NumOfPax is null group by a.order_no,
                     a.offer_no) a
               inner join
           (select a.order_no,
                   a.offer_no,
                   a.offer_basic_price
            from parms.silver_job_sit_fct_trans_order_offer_di a
            where AttractionGroupType = 'Fixed'
              and NumOfPax is null ) b on a.order_no = b.order_no
               and a.offer_no = b.offer_no) t
group by t.order_no,
         t.offer_no,
         t.offer_basic_price;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_calculate_offer_qty_price_tmp2 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.plucode AS `plucode`,
  a.validfrom AS `offer_price`,
  sum(a.product_qty) / a.Quantity AS `validfrom`,
  sum(a.fee_net_amount) AS `calcu_offer_qty`,
  NULL AS `calcu_offer_unit_price`
from (select a.order_no
           , a.offer_no
           , a.offer_id
           , a.plucode
           , a.product_qty
           , a.Quantity
           , a.fee_net_amount
           , a.validfrom
           
      from parms.silver_job_sit_fct_trans_sub_order_product_di a
      where a.AttractionGroupType in ('Multiple', 'Single')
        and a.NumOfPax is null
        and (a.VoucherOnly = 'Yes' or (a.tickettype not in ('Voucher', 'Others') and a.VoucherOnly = 'No'))
        and a.fee_net_amount <> 0 ) a
group by a.order_no
       , a.offer_no
       , a.plucode
       , a.Quantity
       , a.validfrom
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_calculate_offer_qty_price_tmp3 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.plucode AS `plucode`,
  a.visualid AS `visualid`,
  cast(a.numOfPax as bigint) AS `calcu_offer_qty`,
  a.product_basic_price AS `calcu_offer_unit_price`
from (select distinct a.order_no
                    , a.offer_no
                    , a.offer_id
                    , a.plucode
                    , a.visualid
                    , a.product_basic_price
                    , a.numOfPax
                    
      from parms.silver_job_sit_fct_trans_sub_order_product_di a
      where a.numOfPax is not null
        and a.fee_net_amount <> 0 ) a
group by a.order_no
       , a.offer_no
       , a.plucode
       , a.visualid
       , a.numOfPax
       , a.product_basic_price
       ;
