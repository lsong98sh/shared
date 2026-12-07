--*****************************************
-- pams_generate_acctbookflow_fct_tables_1.2
--*****************************************

--2021-12-16 dtp_pams_trans_trans_order与dtp_pams_agent_agent_commission_fee 关联为导致重复数据，所以重复写这部分关联逻辑
drop table if exists rws_pams_report_prd.pams_agent_commission_fee_amount_refund_tmp;
create table if not exists rws_pams_report_prd.pams_agent_commission_fee_amount_refund_tmp as
SELECT distinct trans.order_no
              , trans.trans_type
              , trans.relation_order_no
              , agent.commission_fee_amount
              , agent.commission_tax_amount
              , case
                    when trans.order_no in ('BME220613000746', 'BME220613000748', 'BME220614000681')
                        then '2022-09-22 14:00:00'
                    else agent.commission_status_time end commission_status_time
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


drop table if exists rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp;
create table if not exists rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp as
SELECT aa1.reference_no order_No,
       aa1.create_time,
       aa1.item_value   gst_rate,
       aa1.start_time,
       aa1.end_time,
       aa1.ds
FROM (SELECT b1.reference_no,
             b1.create_time,
             b2.item_value,
             b2.start_time,
             b2.end_time,
             b1.ds
      FROM (SELECT case
                       when a1.tran_type in
                            ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL', 'OFFLINE_TOPUP',
                             'ONLINE_TOPUP')
                           then a1.invoice_No
                       else a1.reference_no end reference_no,
                   MAX(
                           CASE
                               WHEN a1.tran_type IN ('REFUND', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
                                   THEN a2.trans_time
                               ELSE a1.create_time
                               END
                   )                            create_time,
                   a1.ds
            FROM (select *
                  from rws_pams_report_prd.dtp_pams_agent_account_book_flow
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
                                         a.relation_order_no) a2 ON a1.reference_no = a2.order_no
                AND a1.ds = 100031
            GROUP BY case
                         when a1.tran_type in
                              ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL', 'OFFLINE_TOPUP',
                               'ONLINE_TOPUP')
                             then a1.invoice_No
                         else a1.reference_no end,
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

--3720
insert
overwrite table rws_pams_report_prd.fct_acct_book_flow_di partition (ds)
select distinct a.account_book_flow_id
              , a.ACCOUNT_BOOK_TYPE
              , a.TRANSACTION_ID
              , a.TRAN_TYPE
              , a.GALAXY_ORDER_NO
              , a.TA_REFERENCE_NO
              , a.PRE_BALANCE
              , a.CUR_BALANCE
              , a.CHARGE
              , a.BEF_GST_AMOUNT
              , a.GST_AMOUNT
              , case
                    when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                         'COMMISSION_KICK_BACK_REVERSAL')
                        then nvl(n3.filename, n4.filename)
                    else a.INVOICE_NO
    end                                                                              as invoice_no
              , a.SOURCE_TRANSACTION_TIME
              , a.SOURCE_TRANSACTION_DESC
              , a.status
              , a.STATUS_TIME
              , a.CREATE_TIME
              , a.SOURCE_INVOICE_NO
              , b.ta_id
              -- ,b.peoplesoft_ar_account_id
              , case
                    when a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
                        then nvl(a.SOURCE_ACCOUNT_BOOK_ID, b.peoplesoft_ar_account_id) --2021-04-23, 业务侧新增加的字段SOURCE_ACCOUNT_BOOK_ID。业务侧把ta mapping的 account id 记录到流水表。为了防止出现历史数据没有刷新的情况，如果出现字段是空，则依然用老的逻辑从配置表取数据。
                    else null
    end                                                                              as peoplesoft_ar_account_id
              , b.ar_fixed_threshold
              , b.ewallet_fixed_threshold
              , b.credit_limit
              , b.currency
              -- ,b.peoplesoft_ewallet_id
              , case
                    when a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
                        then nvl(a.SOURCE_ACCOUNT_BOOK_ID, b.peoplesoft_ewallet_id)
                    else null
    end                                                                              as peoplesoft_ewallet_id
              , b.galaxy_ar_credit
              , b.galaxy_ewallet
              , c.company_name
              , c.customer_group
              , c.category
              , case
                    when h.payment_mode in ('eWallet', 'CreditCard') and p3.product_chanel = 'Galaxy'
                        then b.galaxy_ewallet
                    when h.payment_mode in ('eWallet', 'CreditCard') and p3.product_chanel = 'Vgs'
                        then b.snapp_ewallet
                    when h.payment_mode in ('AR', 'AR_CREADIT') and p3.product_chanel = 'Galaxy'
                        then b.galaxy_ar_credit
                    when h.payment_mode in ('AR', 'AR_CREADIT') and p3.product_chanel = 'Vgs'
                        then b.snapp_ar_credit
                    else ''
    end                                                                              as galaxy_customer_id
              , h.trans_channel
              , h.payment_mode
              , h.external_order_no
              , h.trans_status
              , d.DICT_NAME                                                          as DICT_NAME_Category      --agent_dictionary: Category DICT_SUB_TYPE=1004
              , g.DICT_NAME                                                          as DICT_NAME_CustomerGroup --agent_dictionary: CustomerGroup  DICT_TYPE=1004
              , e.create_time                                                        as trans_order_fee_create_time
              , e.order_no
              , j.fee_amount
              , k.tax_amount
              , k.fee_net_amount
              , case
                    when f2.commission_status = 'Fixed_Refund'
                        then f2.commission_fee_amount
                    else f.commission_fee_amount end                                    commission_fee_amount
              , case
                    when f2.commission_status = 'Fixed_Refund'
                        then f2.commission_tax_amount
                    else f.commission_tax_amount end                                    commission_tax_amount
              , i.MPGS_ORDER_ID
              , l.agent_commission_order_count
              , nvl(m.card_type, s.card_type)                                        as card_type
              , case
                    when a.tran_type = 'COMMISSION_KICK_BACK'
                        then n.filename
                    when a.tran_type = 'COMMISSION_RETURN'
                        then n2.filename
                    when a.tran_type = 'COMMISSION_KICK_BACK_REDRESSED'
                        then n5.filename
                    when a.tran_type = 'COMMISSION_KICK_BACK_REVERSAL'
                        then n6.filename
                    else ''
    end                                                                              as filename
              , o.MPGS_ORDER_ID                                                      as TOPUP_MPGS_ORDER_ID
              , p1.spec_value                                                        as RwsReferenceNo
              , p2.spec_value                                                        as REFUND_RwsReferenceNo
              , q.spec_value                                                         as ORDER_SOURCE_CHANNEL
              , r.reference_no
              , t.Fixed_com_flag
              , t.commission_flag
              , case
                    when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED')
                        then n3.filename
                    when a.tran_type in ('COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
                        then n4.filename
                    else nvl(n3.filename, n4.filename)
    end                                                                              as tax_invoice_or_credit_note_no
              , nvl(n3.invoice_date, n4.invoice_date)                                as tax_invoice_or_credit_note_date
              , to_char(to_date(lp.spec_value, 'yyyy-mm-dd hh:mi:ss'), 'yyyy-mm-dd') as redressBCInPCC
              , q3.spec_value                                                        as partnersInvoiceNo
              --2021-09-16 Admin fee新需求
              , u.invoice_no                                                         AS admin_fee_invoice_no
              , u.amount                                                             AS Admin_Fee
              , u.bef_gst_amount                                                     AS Admin_Fee_before_GST
              , u.gst_amount                                                         AS Admin_Fee_GST_Amount
              , a.ds
--,${bizdate}
from rws_pams_report_prd.dtp_pams_agent_account_book_flow a
         left outer join
     rws_pams_report_prd.dtp_pams_agent_agent_ta_mapping b
     on a.account_id = b.account_id
--and     b.ds = a.ds
         and b.ds = '100031'
         and b.status in (0, 1)
         left outer join
     rws_pams_report_prd.dtp_pams_agent_agent_ta_company_info c
     on b.ta_id = c.ta_id
--and     b.ds = a.ds
         and c.ds = '100031'
         left outer join
     (select DICT_TYPE
           , DICT_SUB_TYPE
           , DICT_ID
           , DICT_NAME
      from rws_pams_report_prd.dtp_pams_agent_agent_dictionary
      where ds = '100031'
        and DICT_SUB_TYPE = 1004) d
--on      c.customer_group = d.DICT_ID --9 July 2020修改
     on c.category = d.DICT_ID
         left outer join
     (select distinct order_no
                    , substr(create_time, 1, 10) create_time
      from rws_pams_report_prd.dtp_pams_trans_trans_order_fee
      where ds = '100031') e --8 July 2020修改
     on a.REFERENCE_NO = e.order_no
         --and     a.ds = e.ds
--and     e.ds = '100031'
         left outer join
     rws_pams_report_prd.dtp_pams_trans_trans_order h
     on a.REFERENCE_NO = h.order_no
         and h.ds = '100031'
         left outer join
     --目前有以下几种状态
--Attendance_Complete
--Fixed_Complete
--Fixed_Refund
--Tiered_Complete
--Tran type = COMMISSION_KICK_BACK, 对应'Tiered_Complete','Fixed_Complete','Attendance_Complete'
--Tran type = COMMISSION_RETURN, 'Fixed_Refund'
--f 表只用于Fixed_Complete 的数据 Fixed_Refund 走另外的表
         rws_pams_report_prd.dtp_pams_agent_agent_commission_fee f
--on      a.REFERENCE_NO = f.order_no
     on case
            when h.trans_type = 'booking'
                then a.REFERENCE_NO
            else a.REFERENCE_NO
            end = f.order_no
         and case
                 when a.TRAN_TYPE in
                      ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_KICK_BACK_REVERSAL')
                     then 'COMMISSION_KICK_BACK' end = case
                                                           when f.commission_status in
                                                                ('Tiered_Complete', 'Fixed_Complete',
                                                                 'Attendance_Complete')
                                                               then 'COMMISSION_KICK_BACK'
                 end
         and f.ds = '100031'
         left outer join
     rws_pams_report_prd.pams_agent_commission_fee_amount_refund_tmp f2
     on a.REFERENCE_NO = f2.order_no
         and a.TRAN_TYPE = case
                               when f2.commission_status = 'Fixed_Refund'
                                   then 'COMMISSION_RETURN'
             end
         left outer join
     (select DICT_TYPE
           , DICT_SUB_TYPE
           , DICT_ID
           , DICT_NAME
      from rws_pams_report_prd.dtp_pams_agent_agent_dictionary
      where ds = '100031'
        and DICT_TYPE = 1004) g
     on c.customer_group = g.DICT_ID
         and c.category = g.DICT_SUB_TYPE
         left outer join
     rws_pams_report_prd.dtp_pams_paymt_payment_mpgs_trans_record i
     on to_char(i.payment_order_id) = h.payment_no
         and i.ds = '100031'
         left outer join
     (select zq.order_no
           , zq.fee_amount
      from (select order_no
                 , fee_amount
                 , ROW_NUMBER() OVER (PARTITION BY order_no ORDER BY create_time DESC) rn
            from rws_pams_report_prd.dtp_pams_trans_trans_order_fee
            where ds = '100031'
              and fee_type <> '') zq
      where zq.rn = 1) j --9 July 2020新增，取最后一条
     on a.REFERENCE_NO = j.order_no
         left outer join
     (select order_no
           , sum(nvl(tax_amount, 0))     as tax_amount
           , sum(nvl(fee_net_amount, 0)) as fee_net_amount
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_fee
      where ds = '100031'
      group by order_no) k --9 July 2020新增，通过order_no找出订单中所有产品的税，求和
     on a.REFERENCE_NO = k.order_no
         left outer join
     (select order_no
           , count(*) as agent_commission_order_count
      from rws_pams_report_prd.dtp_pams_agent_agent_commission_order
      where ds = '100031'
      group by order_no) l
     on a.REFERENCE_NO = l.order_no
         left outer join
     (select distinct a.external_order_no
                    , c.card_type
      from rws_pams_report_prd.dtp_pams_paymt_payment_order a
               inner join
           rws_pams_report_prd.dtp_pams_paymt_payment_mpgs_trans_record b
           on a.id = b.payment_order_id
               and b.ds = '100031'
               inner join
           rws_pams_report_prd.dtp_pams_paymt_payment_gateway_config c
           on b.payment_gateway_id = c.id
               and c.ds = '100031'

      where a.ds = '100031') m
     on a.REFERENCE_NO = m.external_order_no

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
     on h.order_no = lp.pams_booking_id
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
            where substr(a.filename, 1, 3) in ('PCC', 'PFC')
              and substr(a.filename, 1, 4) not in ('PCCN', 'PFCN')
              and (a.type is null or a.type = 'normal') -- 2021-03-16 修改，业务侧需求变更，新增了type字段，做相应业务变更。
           ) t
      where t.rm = 1) n
     on a.account_book_id = n.account_book_id
         and c.ta_id = n.ta_id
         and case
                 when lp.spec_value is not null
                     then to_char(dateadd(to_date(f.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'),
                                  'yyyy-mm-dd')
                 else to_char(dateadd(to_date(f.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'), 'yyyy-mm-dd')
                 end = substr(n.invoice_date, 1, 10)

         left outer join -- adding join for BME-2420, BME-2547 PCC Redress changes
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
           from dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
           where substr(a.filename, 1, 3) in ('PCC', 'PFC')
             and substr(a.filename, 1, 4) not in ('PCCN', 'PFCN')
             and (a.type is null or a.type = 'redress') -- 2023-11-23 修改，pcc redress需要 redress invoice_number
          ) t
     where t.rm = 1) n5
                         on a.account_book_id = n5.account_book_id
                             and c.ta_id = n5.ta_id
                             and case
                                     when lp.spec_value is not null
                                         then to_char(
                                             dateadd(to_date(f.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'),
                                             'yyyy-mm-dd')
                                     else to_char(
                                             dateadd(to_date(f.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'),
                                             'yyyy-mm-dd')
                                     end = substr(n5.invoice_date, 1, 10)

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
            from dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 3) in ('PCC', 'PFC')
              and substr(a.filename, 1, 4) not in ('PCCN', 'PFCN')
              and (a.type is null or a.type = 'rollback') -- 2023-11-23 修改，pcc redress需要 reverse invoice_number
           ) t
      where t.rm = 1) n6
     on a.account_book_id = n6.account_book_id
         and c.ta_id = n6.ta_id
         and case
                 when lp.spec_value is not null
                     then to_char(dateadd(to_date(f.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'),
                                  'yyyy-mm-dd')
                 else to_char(dateadd(to_date(f.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'), 'yyyy-mm-dd')
                 end = substr(n6.invoice_date, 1, 10)

         left outer join
     (select order_No, max(gst_rate) gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp
      group by order_No, ds) a1
     on a.REFERENCE_NO = a1.order_NO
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
     where t.rm = 1) n2
                         on a.account_book_id = n2.account_book_id
                             and c.ta_id = n2.ta_id
--and     a1.gst_rate = n2.gst_rate
                             and cast(a1.gst_rate as int) = cast(n2.gst_rate as int)
                             and case
                                     when lp.spec_value is not null
                                         then to_char(
                                             dateadd(to_date(f2.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1,
                                                     'dd'), 'yyyy-mm-dd')
                                     else to_char(dateadd(to_date(f2.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1,
                                                          'dd'), 'yyyy-mm-dd')
                                     end = substr(n2.invoice_date, 1, 10)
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
      where t.rm = 1) n3
     on a.account_book_id = n3.account_book_id
         and c.ta_id = n3.ta_id
         and case
                 when lp.spec_value is not null
                     then to_char(dateadd(to_date(f.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'),
                                  'yyyy-mm-dd')
                 else to_char(dateadd(to_date(f.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'), 'yyyy-mm-dd')
                 end = substr(n3.invoice_date, 1, 10)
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
      where t.rm = 1) n4
     on a.account_book_id = n4.account_book_id
         and c.ta_id = n4.ta_id
         and case
                 when lp.spec_value is not null
                     then to_char(dateadd(to_date(f2.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'),
                                  'yyyy-mm-dd')
                 else to_char(dateadd(to_date(f2.commission_status_time, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'), 'yyyy-mm-dd')
                 end = substr(n4.invoice_date, 1, 10)
         left outer join
     (select distinct a.ALIAS_ORDER_ID
                    , b.MPGS_ORDER_ID
      from rws_pams_report_prd.dtp_pams_paymt_payment_order a
               inner join
           rws_pams_report_prd.dtp_pams_paymt_payment_mpgs_trans_record b
           on a.ID = b.PAYMENT_ORDER_ID
               and b.ds = '100031'

      where a.ds = '100031') o
     on GET_JSON_OBJECT(a.Remark, '$.PAYMENT_ORDER_ID') = o.ALIAS_ORDER_ID
         left outer join
     (select distinct order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'RwsReferenceNo'
        and ds = '100031') p1
     on a.REFERENCE_NO = p1.order_no
         left outer join
     (select distinct order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
      where spec_name = 'RwsReferenceNo'
        and ds = '100031') p2
     on h.relation_order_no = p2.order_no
         left outer join
     (select distinct order_no
                    , product_chanel
      from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product
      where product_chanel in ('Galaxy', 'Vgs')
        and ds = '100031') p3
     on a.REFERENCE_NO = p3.order_no
         left outer join
     (select distinct order_no
                    , spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_order_spec
      where spec_name = 'ORDER_SOURCE_CHANNEL'
        and ds = '100031') q
     on a.REFERENCE_NO = q.order_no
         left outer join
     (select order_no
           , min(spec_value) spec_value
      from rws_pams_report_prd.dtp_pams_trans_trans_order_spec
      where spec_name = 'partnersInvoiceNo'
        and ds = '100031'
      group by order_no) q3
     on case
            when h.trans_type = 'booking'
                then h.order_no
            when h.trans_type in ('refund', 'revalidation')
                then h.relation_order_no
            end = q3.order_no
         left outer join
     (select order_no
           , concat_ws(',', sort_array(split(wm_concat(';', reference_no), ';'))) as reference_no
      from (select distinct order_no
                          , decode(reference_no, '', null, reference_no) as reference_no
            from rws_pams_report_prd.dtp_pams_trans_trans_order_delivery
            where ds = '100031') t
      group by order_no) r
     on a.REFERENCE_NO = r.order_no
         left outer join
     (select distinct a.ALIAS_ORDER_ID
                    , c.CARD_TYPE
      from rws_pams_report_prd.dtp_pams_paymt_payment_order a
               inner join
           rws_pams_report_prd.dtp_pams_paymt_payment_sub_order b
           on a.ID = b.PAYMENT_ORDER_ID
               and b.ds = '100031'
               inner join
           rws_pams_report_prd.dtp_pams_paymt_payment_gateway_config c
           on b.payment_gateway_id = c.id
               and c.ds = '100031'

      where a.ds = '100031') s
     on GET_JSON_OBJECT(a.Remark, '$.PAYMENT_ORDER_ID') = s.ALIAS_ORDER_ID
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
               and d.ds = '100031'
               left outer join
           rws_pams_report_prd.dtp_pams_agent_agent_commission_template e
           on c.tpl_id = e.tpl_id
               and e.status = 'Active'
               and e.commission_type = 'Fixed'
               and e.ds = '100031'

      where a.commodity_type = 'Plu'
        and a.ds = '100031'
      group by a.order_no) t
     on case
            when h.trans_type = 'booking'
                then h.order_no
            when h.trans_type in ('refund', 'revalidation')
                then h.relation_order_no
            end = t.order_no
         --date_format(d.trans_time,'%Y-%m-%d %h:%m:%s' between(c.transaction_date_from,c.transaction_date_to);
--2021-09-16 Admin fee新需求
         LEFT OUTER JOIN
     rws_pams_report_prd.DTP_PAMS_AGENT_ACCOUNT_WITHDRAWAL_ADMIN_FEE U
     ON A.ACCOUNT_BOOK_FLOW_ID = U.ACCOUNT_BOOK_FLOW_ID
         AND U.DS = '100031'
where --a.status_time >= '2020-01-01'
--and     a.status_time < '2020-06-01'
--        a.ds >= '2020-01-01'
--and     a.ds < '2020-06-01';
      a.ds = '100031';


insert
overwrite table rws_pams_report_prd.fct_acct_book_flow_di_update_transaction_date partition (ds)
select a.account_book_flow_id
     , a.account_book_type
     , a.transaction_id
     , a.tran_type
     , a.galaxy_order_no
     , a.ta_reference_no
     , a.pre_balance
     , case
           when a.account_book_flow_id = '500251' then '69407.90'
           when a.account_book_flow_id = '831629' then '598515.44'
           when a.account_book_flow_id = '1177152' then '2245035.42'
           else a.cur_balance end  cur_balance
     , a.charge
     , a.bef_gst_amount
     , a.gst_amount
     , a.invoice_no
     , a.source_transaction_time
     , a.source_transaction_desc
     , a.status
     , case
           when length(b.pams_booking_Id) > 0
               then b.ori_transaction_date
           else a.status_time end
     , a.create_time
     , a.source_invoice_no
     , a.ta_id
     , a.peoplesoft_ar_account_id
     , a.ar_fixed_threshold
     , a.ewallet_fixed_threshold
     , a.credit_limit
     , a.currency
     , a.peoplesoft_ewallet_id
     , a.galaxy_ar_credit
     , a.galaxy_ewallet
     , a.company_name
     , a.customer_group
     , a.category
     , a.galaxy_customer_id
     , a.trans_channel
     , a.payment_mode
     , a.external_order_no
     , case
           when a.order_No in ('BME211231019838', 'BME220114000066')
               then 'ArchiveFailed'
           else a.trans_status end trans_status
     , a.dict_name_category
     , a.dict_name_customergroup
     , a.trans_order_fee_create_time
     , a.order_no
     , a.fee_amount
     , a.tax_amount
     , a.fee_net_amount
     , a.commission_fee_amount
     , a.commission_tax_amount
     , a.mpgs_order_id
     , a.agent_commission_order_count
     , a.card_type
     , a.filename
     , a.topup_mpgs_order_id
     , a.rwsreferenceno
     , a.refund_rwsreferenceno
     , a.order_source_channel
     , a.reference_no
     , a.fixed_com_flag
     , a.commission_flag
     , a.tax_invoice_or_credit_note_no
     , a.tax_invoice_or_credit_note_date
     , a.redressbcinpcc
     , a.partnersinvoiceno
     , a.admin_fee_invoice_no
     , a.admin_fee
     , a.admin_fee_before_gst
     , a.admin_fee_gst_amount
     , a.ds
from rws_pams_report_prd.fct_acct_book_flow_di a
         left join (select distinct pams_booking_Id, ori_transaction_date
                    from rws_pams_report_prd.dws_pams_transaction_date_for_balance_summary_report) b
                   on a.order_no = b.pams_booking_Id
where a.ds <> -1;

--need to discuss with samantha again ,which invoice_date is correct
insert
overwrite table rws_pams_report_prd.fct_agent_buyer_created_tax_invoice_di partition (ds)
select a.filename
     , a.raw_invoice_date    invoice_date
     , a.ta_id
     , b.ACCOUNT_BOOK_ID
     , b.ACCOUNT_BOOK_TYPE
     , b.TRAN_TYPE
     , b.GST_AMOUNT
     , b.BEF_GST_AMOUNT
     , b.charge
     , b.CREATE_TIME
     , c.peoplesoft_ewallet_id
     , c.peoplesoft_ar_account_id
     , c.galaxy_ewallet
     , c.galaxy_ar_credit
     , d.company_name
     , d.gst_reg_no
     , e.filename         as tax_invoice_or_credit_note_no
     , e.raw_invoice_date as tax_invice_or_credit_note_date
     , c.snapp_ewallet
     , c.snapp_ar_credit
     , b.product_chanel
     , 100031                ds
from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
         left outer join
     rws_pams_report_prd.dtp_pams_agent_agent_ta_mapping c
     on a.ta_id = c.ta_id
         and c.ds = '100031'
         left outer join
     rws_pams_report_prd.dtp_pams_agent_agent_ta_company_info d
     on a.ta_id = d.ta_id
         and d.ds = '100031'
         left outer join
     (select a.account_book_id
           , nvl(a1.CREATE_TIME, a.CREATE_TIME) as "CREATE_TIME"
           , a.ACCOUNT_BOOK_TYPE
           , a.TRAN_TYPE
           , a.GST_AMOUNT
           , a.BEF_GST_AMOUNT
           , a.charge
           , p3.product_chanel
      from rws_pams_report_prd.dtp_pams_agent_account_book_flow a
               left outer join
           (select pams_booking_id
                 , transaction_date as spec_value
            from (select pams_booking_id
                       , transaction_date
                       , ROW_NUMBER() OVER(PARTITION BY pams_booking_id
                                    ORDER BY transaction_date desc
                                    ) RM
                  from rws_pams_report_prd.report_fixed_commission_support
                  where (bci_no like '%R' or pcc_no like '%R')
                    and ds = '100031') t
            where t.rm = 1) lp
           on a.REFERENCE_NO = lp.pams_booking_id
               left OUTER JOIN rws_pams_report_prd.dtp_pams_agent_account_book_flow a1
                               ON a.reference_no = a1.reference_no
                                   AND a1.tran_type = 'COMMISSION_KICK_BACK_REDRESSED'
                                   AND a1.ds = '100031'
               left outer join
           (select distinct order_no
                          , product_chanel
            from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product
            where product_chanel in ('Galaxy', 'Vgs')
              and ds = '100031') p3
           on a.REFERENCE_NO = p3.order_no

      where a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_KICK_BACK_REVERSAL')
        and a.ds = '100031') b
     on a.account_book_id = b.account_book_id
         and d.ta_id = a.ta_id
         and to_char(dateadd(to_date(b.CREATE_TIME, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'), 'yyyy-mm-dd') =
             substr(a.invoice_date, 1, 10)
         and substr(a.filename, 1, 3) in ('PCC', 'PFC')
         and substr(a.filename, 1, 4) not in ('PCCN', 'PFCN')
         left outer join
     (select invoice_date
           , ta_id
           , filename
           , account_book_id
           , raw_invoice_date
      from (select invoice_date
                 , ta_id
                 , filename
                 , account_book_id
                 , raw_invoice_date
                 , ROW_NUMBER() OVER(PARTITION BY invoice_date, ta_id, account_book_id
                        ORDER BY a.created_time desc
                            ,a.id desc
                        ) RM
            from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 3) in ('PTU')
              and substr(a.filename, 1, 4) not in ('PTUN')
              and (a.type is null or a.type = 'normal') -- 2021-03-16 修改，业务侧需求变更，新增了type字段，做相应业务变更。
           ) t
      where t.rm = 1) e
     on substr(a.invoice_date, 1, 10) = substr(e.invoice_date, 1, 10)
         and a.account_book_id = e.account_book_id
         and a.ta_id = e.ta_id

where (a.type is null or a.type = 'normal') -- 2021-03-16 修改，业务侧需求变更，新增了type字段，做相应业务变更。
union all
select a.filename
     , a.raw_invoice_date    invoice_date
     , a.ta_id
     , b.ACCOUNT_BOOK_ID
     , b.ACCOUNT_BOOK_TYPE
     , b.TRAN_TYPE
     , b.GST_AMOUNT
     , b.BEF_GST_AMOUNT
     , b.charge
     , b.CREATE_TIME
     , c.peoplesoft_ewallet_id
     , c.peoplesoft_ar_account_id
     , c.galaxy_ewallet
     , c.galaxy_ar_credit
     , d.company_name
     , d.gst_reg_no
     , e.filename         as tax_invoice_or_credit_note_no
     , e.raw_invoice_date as tax_invice_or_credit_note_date
     , c.snapp_ewallet
     , c.snapp_ar_credit
     , b.product_chanel
     , 100031                ds
from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
         left outer join
     rws_pams_report_prd.dtp_pams_agent_agent_ta_mapping c
     on a.ta_id = c.ta_id
         and c.ds = '100031'
         left outer join
     rws_pams_report_prd.dtp_pams_agent_agent_ta_company_info d
     on a.ta_id = d.ta_id
         and d.ds = '100031'
         left outer join
     (select a.account_book_id
           , a.CREATE_TIME
           , a.ACCOUNT_BOOK_TYPE
           , a.TRAN_TYPE
           , a.GST_AMOUNT
           , a.BEF_GST_AMOUNT
           , a.charge
           , a1.gst_rate
           , p3.product_chanel
      from rws_pams_report_prd.dtp_pams_agent_account_book_flow a
               left outer join
           (select pams_booking_id
                 , transaction_date as spec_value
            from (select pams_booking_id
                       , transaction_date
                       , ROW_NUMBER() OVER(PARTITION BY pams_booking_id
                                    ORDER BY transaction_date desc
                                    ) RM
                  from rws_pams_report_prd.report_fixed_commission_support
                  where (bci_no like '%R' or pcc_no like '%R')
                    and ds = '100031') t
            where t.rm = 1) lp
           on a.REFERENCE_NO = lp.pams_booking_id

               left outer join
           (select order_No, max(gst_rate) gst_rate, ds
            from rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp
            group by order_No, ds) a1
           on a.reference_No = a1.order_no
               left outer join
           (select distinct order_no
                          , product_chanel
            from rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product
            where product_chanel in ('Galaxy', 'Vgs')
              and ds = '100031') p3
           on a.REFERENCE_NO = p3.order_no

      where a.tran_type in ('COMMISSION_RETURN')
        and a.ds = '100031') b
     on a.account_book_id = b.account_book_id
         and d.ta_id = a.ta_id
         and to_char(dateadd(to_date(b.CREATE_TIME, 'yyyy-mm-dd hh:mi:ss'), 1, 'dd'), 'yyyy-mm-dd') =
             substr(a.invoice_date, 1, 10)
         and substr(a.filename, 1, 4) in ('PCCN', 'PFCN')
--and     a.gst_rate = b.gst_rate
         and cast(a.gst_rate as int) = cast(b.gst_rate as int)
         left outer join
     (select invoice_date
           , ta_id
           , filename
           , account_book_id
           , raw_invoice_date
      from (select invoice_date
                 , ta_id
                 , filename
                 , account_book_id
                 , raw_invoice_date
                 , ROW_NUMBER() OVER(PARTITION BY invoice_date, ta_id, account_book_id
                        ORDER BY a.created_time desc
                            ,a.id desc
                        ) RM
            from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 4) in ('PTCN')
              and (a.type is null or a.type = 'normal') -- 2021-03-16 修改，业务侧需求变更，新增了type字段，做相应业务变更。
           ) t
      where t.rm = 1) e
     on substr(a.invoice_date, 1, 10) = substr(e.invoice_date, 1, 10)
         and a.account_book_id = e.account_book_id
         and a.ta_id = e.ta_id

where (a.type is null or a.type = 'normal');
