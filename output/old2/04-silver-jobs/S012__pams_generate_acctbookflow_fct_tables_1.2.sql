-- ---------------------------------------------------------------------------
-- key      : S012
-- job      : pams_generate_acctbookflow_fct_tables_1.2
-- layer    : silver
-- variant  : legacy
-- target(s): parms.silver_job_sit_pams_agent_commission_fee_amount_refund_tmp, parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp, parms.silver_job_sit_fct_acct_book_flow_di, parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date, parms.silver_job_sit_fct_agent_buyer_created_tax_invoice_di
-- baseline : toolkit/_baseline/prd_dataworks/pams_generate_acctbookflow_fct_tables_1.2.sql
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'dropped_ddl': 2, 'pipes': 0, 'decode': 1, 'decode_left': 0, 'wm_concat': 1, 'decimal': 0, 'hints': 0, 'nvl': 9, 'datefunc': 45, 'trunc': 0, 'star': 1}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_pams_agent_commission_fee_amount_refund_tmp: 9 列 1:1; silver_job_sit_pams_agent_get_account_gst_rate_tmp: 5 列 1:1; silver_job_sit_fct_acct_book_flow_di: 列数不匹配 n=63 契约=72(期望 72)，跳过; silver_job_sit_fct_acct_book_flow_di_update_transaction_date: 列数不匹配 n=63 契约=72(期望 72)，跳过; silver_job_sit_fct_agent_buyer_created_tax_invoice_di: 契约缺失，跳过
CREATE OR REPLACE TABLE parms.silver_job_sit_pams_agent_commission_fee_amount_refund_tmp USING DELTA AS
SELECT
  distinct trans.order_no AS `order_no`,
  trans.trans_type AS `trans_type`,
  trans.relation_order_no AS `relation_order_no`,
  agent.commission_fee_amount AS `commission_fee_amount`,
  agent.commission_tax_amount AS `commission_tax_amount`,
  case
                    when trans.order_no in ('BME220613000746', 'BME220613000748', 'BME220614000681')
                        then '2022-09-22 14:00:00'
                    else agent.commission_status_time end AS `commission_status_time`,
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

CREATE OR REPLACE TABLE parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp USING DELTA AS
SELECT
  aa1.reference_no AS `order_no`,
  aa1.create_time AS `create_time`,
  aa1.item_value AS `gst_rate`,
  aa1.start_time AS `start_time`,
  aa1.end_time AS `end_time`
FROM (SELECT b1.reference_no,
             b1.create_time,
             b2.item_value,
             b2.start_time,
             b2.end_time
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
                   )                            create_time
            FROM (select `account_book_flow_id`, `account_book_id`, `account_book_type`, `account_id`, `transaction_id`, `tran_type`, `reference_no`, `galaxy_order_no`, `ta_reference_no`, `pre_balance`, `cur_balance`, `charge`, `flow`, `gst_amount`, `bef_gst_amount`, `tax_ratio`, `invoice_no`, `source_transaction_id`, `source_transaction_time`, `source_transaction_desc`, `source_system`, `remark`, `status`, `status_time`, `create_time`, `update_time`, `creator`, `updater`, `source_invoice_no`, `source_account_book_id`,, from parms.silver_job_sit_dtp_pams_agent_account_book_flow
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
                                         a.relation_order_no) a2 ON a1.reference_no = a2.order_no GROUP BY case
                         when a1.tran_type in
                              ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL', 'OFFLINE_TOPUP',
                               'ONLINE_TOPUP')
                             then a1.invoice_No
                         else a1.reference_no end) b1
               INNER JOIN (SELECT item_value,
                                  start_time,
                                  end_time
                           FROM bme.bronze_raw_bme_product_migration_test__prod_common_config
                           WHERE SUB_FUNC = 'GST_RATE_CONFIG'
                             AND SUB_FUN_NAME = 'GST Rate Config' ) b2 ON 1 = 1) aa1
WHERE aa1.create_time >= aa1.start_time
  AND aa1.create_time < aa1.end_time;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_acct_book_flow_di USING DELTA AS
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
                        then coalesce(n3.filename, n4.filename)
                    else a.INVOICE_NO
    end                                                                              as invoice_no
              , a.SOURCE_TRANSACTION_TIME
              , a.SOURCE_TRANSACTION_DESC
              , a.status
              , a.STATUS_TIME
              , a.CREATE_TIME
              , a.SOURCE_INVOICE_NO
              , b.ta_id
              
              , case
                    when a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
                        then coalesce(a.SOURCE_ACCOUNT_BOOK_ID, b.peoplesoft_ar_account_id) 
                    else null
    end                                                                              as peoplesoft_ar_account_id
              , b.ar_fixed_threshold
              , b.ewallet_fixed_threshold
              , b.credit_limit
              , b.currency
              
              , case
                    when a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
                        then coalesce(a.SOURCE_ACCOUNT_BOOK_ID, b.peoplesoft_ewallet_id)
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
              , d.DICT_NAME                                                          as DICT_NAME_Category      
              , g.DICT_NAME                                                          as DICT_NAME_CustomerGroup 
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
              , coalesce(m.card_type, s.card_type)                                        as card_type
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
                    else coalesce(n3.filename, n4.filename)
    end                                                                              as tax_invoice_or_credit_note_no
              , coalesce(n3.invoice_date, n4.invoice_date)                                as tax_invoice_or_credit_note_date
              , date_format(to_timestamp(lp.spec_value, 'yyyy-MM-dd HH:mm:ss'), 'yyyy-MM-dd') as redressBCInPCC
              , q3.spec_value                                                        as partnersInvoiceNo
              
              , u.invoice_no                                                         AS admin_fee_invoice_no
              , u.amount                                                             AS Admin_Fee
              , u.bef_gst_amount                                                     AS Admin_Fee_before_GST
              , u.gst_amount                                                         AS Admin_Fee_GST_Amount
              

from parms.silver_job_sit_dtp_pams_agent_account_book_flow a
         left outer join
     pams.bronze_raw_rwsdb_sit_agent__agent_ta_mapping b
     on a.account_id = b.account_id

         and b.status in (0, 1)
         left outer join
     pams.bronze_raw_rwsdb_sit_agent__agent_ta_company_info c
     on b.ta_id = c.ta_id left outer join
     (select DICT_TYPE
           , DICT_SUB_TYPE
           , DICT_ID
           , DICT_NAME
      from pams.bronze_raw_rwsdb_sit_agent__agent_dictionary
      where DICT_SUB_TYPE = 1004) d

     on c.category = d.DICT_ID
         left outer join
     (select distinct order_no
                    , substr(create_time, 1, 10) create_time
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_fee
      ) e 
     on a.REFERENCE_NO = e.order_no
         

         left outer join
     parms.silver_job_sit_correct_trans_order h
     on a.REFERENCE_NO = h.order_no left outer join
     







         parms.silver_job_sit_dtp_pams_agent_agent_commission_fee f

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
                 end left outer join
     parms.silver_job_sit_pams_agent_commission_fee_amount_refund_tmp f2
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
      from pams.bronze_raw_rwsdb_sit_agent__agent_dictionary
      where DICT_TYPE = 1004) g
     on c.customer_group = g.DICT_ID
         and c.category = g.DICT_SUB_TYPE
         left outer join
     parms.silver_job_sit_correct_paymt_payment_mpgs_trans_record i
     on cast(i.payment_order_id as string) = h.payment_no left outer join
     (select zq.order_no
           , zq.fee_amount
      from (select order_no
                 , fee_amount
                 , ROW_NUMBER() OVER (PARTITION BY order_no ORDER BY create_time DESC) rn
            from bme.bronze_raw_bme_transaction_migration_test__trans_order_fee
            where fee_type <> '') zq
      where zq.rn = 1) j 
     on a.REFERENCE_NO = j.order_no
         left outer join
     (select order_no
           , sum(coalesce(tax_amount, 0))     as tax_amount
           , sum(coalesce(fee_net_amount, 0)) as fee_net_amount
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_fee
      group by order_no) k 
     on a.REFERENCE_NO = k.order_no
         left outer join
     (select order_no
           , count(*) as agent_commission_order_count
      from pams.bronze_raw_rwsdb_sit_agent__agent_commission_order
      group by order_no) l
     on a.REFERENCE_NO = l.order_no
         left outer join
     (select distinct a.external_order_no
                    , c.card_type
      from bme.bronze_raw_bmepaymentsit__payment_order a
               inner join
           parms.silver_job_sit_correct_paymt_payment_mpgs_trans_record b
           on a.id = b.payment_order_id inner join
           bme.bronze_raw_bmepaymentsit__payment_gateway_config c
           on b.payment_gateway_id = c.id ) m
     on a.REFERENCE_NO = m.external_order_no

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
            from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 3) in ('PCC', 'PFC')
              and substr(a.filename, 1, 4) not in ('PCCN', 'PFCN')
              and (a.type is null or a.type = 'normal') 
           ) t
      where t.rm = 1) n
     on a.account_book_id = n.account_book_id
         and c.ta_id = n.ta_id
         and case
                 when lp.spec_value is not null
                     then date_format(date_add(to_timestamp(f.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                 else date_format(date_add(to_timestamp(f.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                 end = substr(n.invoice_date, 1, 10)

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
             and (a.type is null or a.type = 'redress') 
          ) t
     where t.rm = 1) n5
                         on a.account_book_id = n5.account_book_id
                             and c.ta_id = n5.ta_id
                             and case
                                     when lp.spec_value is not null
                                         then date_format(date_add(to_timestamp(f.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                                     else date_format(date_add(to_timestamp(f.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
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
            from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 3) in ('PCC', 'PFC')
              and substr(a.filename, 1, 4) not in ('PCCN', 'PFCN')
              and (a.type is null or a.type = 'rollback') 
           ) t
      where t.rm = 1) n6
     on a.account_book_id = n6.account_book_id
         and c.ta_id = n6.ta_id
         and case
                 when lp.spec_value is not null
                     then date_format(date_add(to_timestamp(f.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                 else date_format(date_add(to_timestamp(f.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                 end = substr(n6.invoice_date, 1, 10)

         left outer join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
      group by order_No) a1
     on a.REFERENCE_NO = a1.order_NO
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
     where t.rm = 1) n2
                         on a.account_book_id = n2.account_book_id
                             and c.ta_id = n2.ta_id

                             and cast(a1.gst_rate as int) = cast(n2.gst_rate as int)
                             and case
                                     when lp.spec_value is not null
                                         then date_format(date_add(to_timestamp(f2.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                                     else date_format(date_add(to_timestamp(f2.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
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
            from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 3) = 'PTU'
              and substr(a.filename, 1, 4) not in ('PTUN')
              and (a.type is null or a.type = 'normal') 
           ) t
      where t.rm = 1) n3
     on a.account_book_id = n3.account_book_id
         and c.ta_id = n3.ta_id
         and case
                 when lp.spec_value is not null
                     then date_format(date_add(to_timestamp(f.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                 else date_format(date_add(to_timestamp(f.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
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
            from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 4) in ('PTCN')
              and (a.type is null or a.type = 'normal') 
           ) t
      where t.rm = 1) n4
     on a.account_book_id = n4.account_book_id
         and c.ta_id = n4.ta_id
         and case
                 when lp.spec_value is not null
                     then date_format(date_add(to_timestamp(f2.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                 else date_format(date_add(to_timestamp(f2.commission_status_time, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd')
                 end = substr(n4.invoice_date, 1, 10)
         left outer join
     (select distinct a.ALIAS_ORDER_ID
                    , b.MPGS_ORDER_ID
      from bme.bronze_raw_bmepaymentsit__payment_order a
               inner join
           parms.silver_job_sit_correct_paymt_payment_mpgs_trans_record b
           on a.ID = b.PAYMENT_ORDER_ID ) o
     on GET_JSON_OBJECT(a.Remark, '$.PAYMENT_ORDER_ID') = o.ALIAS_ORDER_ID
         left outer join
     (select distinct order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'RwsReferenceNo' ) p1
     on a.REFERENCE_NO = p1.order_no
         left outer join
     (select distinct order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec
      where spec_name = 'RwsReferenceNo' ) p2
     on h.relation_order_no = p2.order_no
         left outer join
     (select distinct order_no
                    , product_chanel
      from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product
      where product_chanel in ('Galaxy', 'Vgs') ) p3
     on a.REFERENCE_NO = p3.order_no
         left outer join
     (select distinct order_no
                    , spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_spec
      where spec_name = 'ORDER_SOURCE_CHANNEL' ) q
     on a.REFERENCE_NO = q.order_no
         left outer join
     (select order_no
           , min(spec_value) spec_value
      from bme.bronze_raw_bme_transaction_migration_test__trans_order_spec
      where spec_name = 'partnersInvoiceNo' group by order_no) q3
     on case
            when h.trans_type = 'booking'
                then h.order_no
            when h.trans_type in ('refund', 'revalidation')
                then h.relation_order_no
            end = q3.order_no
         left outer join
     (select order_no
           , concat_ws(',', sort_array(split(concat_ws(',', sort_array(collect_list(reference_no))), ';'))) as reference_no
      from (select distinct order_no
                          , CASE WHEN reference_no = '' THEN null ELSE reference_no END as reference_no
            from bme.bronze_raw_bme_transaction_migration_test__trans_order_delivery
            ) t
      group by order_no) r
     on a.REFERENCE_NO = r.order_no
         left outer join
     (select distinct a.ALIAS_ORDER_ID
                    , c.CARD_TYPE
      from bme.bronze_raw_bmepaymentsit__payment_order a
               inner join
           bme.bronze_raw_bmepaymentsit__payment_sub_order b
           on a.ID = b.PAYMENT_ORDER_ID inner join
           bme.bronze_raw_bmepaymentsit__payment_gateway_config c
           on b.payment_gateway_id = c.id ) s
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
      from pams.bronze_raw_rwsdb_sit_agent__agent_commission_order_commodity_catalog a
               inner join
           pams.bronze_raw_rwsdb_sit_agent__agent_commission_commodity_catalog b
           on a.commodity_path = b.commodity_path inner join
           pams.bronze_raw_rwsdb_sit_agent__agent_commission_commodity_binding c
           on b.commodity_catalog_id = c.commodity_catalog_id inner join
           pams.bronze_raw_rwsdb_sit_agent__agent_commission_template d
           on c.tpl_id = d.tpl_id
               and d.status = 'Active' left outer join
           pams.bronze_raw_rwsdb_sit_agent__agent_commission_template e
           on c.tpl_id = e.tpl_id
               and e.status = 'Active'
               and e.commission_type = 'Fixed' where a.commodity_type = 'Plu' group by a.order_no) t
     on case
            when h.trans_type = 'booking'
                then h.order_no
            when h.trans_type in ('refund', 'revalidation')
                then h.relation_order_no
            end = t.order_no
         

         LEFT OUTER JOIN
     pams.bronze_raw_rwsdb_sit_agent__account_withdrawal_admin_fee U
     ON A.ACCOUNT_BOOK_FLOW_ID = U.ACCOUNT_BOOK_FLOW_ID ;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date USING DELTA AS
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
     
from parms.silver_job_sit_fct_acct_book_flow_di a
         left join (select distinct pams_booking_Id, ori_transaction_date
                    from parms.silver_job_sit_dws_pams_transaction_date_for_balance_summary_report) b
                   on a.order_no = b.pams_booking_Id
;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_agent_buyer_created_tax_invoice_di USING DELTA AS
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
     
from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
         left outer join
     pams.bronze_raw_rwsdb_sit_agent__agent_ta_mapping c
     on a.ta_id = c.ta_id left outer join
     pams.bronze_raw_rwsdb_sit_agent__agent_ta_company_info d
     on a.ta_id = d.ta_id left outer join
     (select a.account_book_id
           , coalesce(a1.CREATE_TIME, a.CREATE_TIME) as "CREATE_TIME"
           , a.ACCOUNT_BOOK_TYPE
           , a.TRAN_TYPE
           , a.GST_AMOUNT
           , a.BEF_GST_AMOUNT
           , a.charge
           , p3.product_chanel
      from parms.silver_job_sit_dtp_pams_agent_account_book_flow a
               left outer join
           (select pams_booking_id
                 , transaction_date as spec_value
            from (select pams_booking_id
                       , transaction_date
                       , ROW_NUMBER() OVER(PARTITION BY pams_booking_id
                                    ORDER BY transaction_date desc
                                    ) RM
                  from bme.bronze_raw_bmereport__report_fixed_commission_support
                  where (bci_no like '%R' or pcc_no like '%R') ) t
            where t.rm = 1) lp
           on a.REFERENCE_NO = lp.pams_booking_id
               left OUTER JOIN parms.silver_job_sit_dtp_pams_agent_account_book_flow a1
                               ON a.reference_no = a1.reference_no
                                   AND a1.tran_type = 'COMMISSION_KICK_BACK_REDRESSED' left outer join
           (select distinct order_no
                          , product_chanel
            from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product
            where product_chanel in ('Galaxy', 'Vgs') ) p3
           on a.REFERENCE_NO = p3.order_no

      where a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_KICK_BACK_REVERSAL') ) b
     on a.account_book_id = b.account_book_id
         and d.ta_id = a.ta_id
         and date_format(date_add(to_timestamp(b.CREATE_TIME, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd') =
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
            from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 3) in ('PTU')
              and substr(a.filename, 1, 4) not in ('PTUN')
              and (a.type is null or a.type = 'normal') 
           ) t
      where t.rm = 1) e
     on substr(a.invoice_date, 1, 10) = substr(e.invoice_date, 1, 10)
         and a.account_book_id = e.account_book_id
         and a.ta_id = e.ta_id

where (a.type is null or a.type = 'normal') 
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
     
from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
         left outer join
     pams.bronze_raw_rwsdb_sit_agent__agent_ta_mapping c
     on a.ta_id = c.ta_id left outer join
     pams.bronze_raw_rwsdb_sit_agent__agent_ta_company_info d
     on a.ta_id = d.ta_id left outer join
     (select a.account_book_id
           , a.CREATE_TIME
           , a.ACCOUNT_BOOK_TYPE
           , a.TRAN_TYPE
           , a.GST_AMOUNT
           , a.BEF_GST_AMOUNT
           , a.charge
           , a1.gst_rate
           , p3.product_chanel
      from parms.silver_job_sit_dtp_pams_agent_account_book_flow a
               left outer join
           (select pams_booking_id
                 , transaction_date as spec_value
            from (select pams_booking_id
                       , transaction_date
                       , ROW_NUMBER() OVER(PARTITION BY pams_booking_id
                                    ORDER BY transaction_date desc
                                    ) RM
                  from bme.bronze_raw_bmereport__report_fixed_commission_support
                  where (bci_no like '%R' or pcc_no like '%R') ) t
            where t.rm = 1) lp
           on a.REFERENCE_NO = lp.pams_booking_id

               left outer join
           (select order_No, max(gst_rate) gst_rate
            from parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
            group by order_No) a1
           on a.reference_No = a1.order_no
               left outer join
           (select distinct order_no
                          , product_chanel
            from bme.bronze_raw_bme_transaction_migration_test__trans_sub_order_product
            where product_chanel in ('Galaxy', 'Vgs') ) p3
           on a.REFERENCE_NO = p3.order_no

      where a.tran_type in ('COMMISSION_RETURN') ) b
     on a.account_book_id = b.account_book_id
         and d.ta_id = a.ta_id
         and date_format(date_add(to_timestamp(b.CREATE_TIME, 'yyyy-MM-dd HH:mm:ss'), 1), 'yyyy-MM-dd') =
             substr(a.invoice_date, 1, 10)
         and substr(a.filename, 1, 4) in ('PCCN', 'PFCN')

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
            from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
            where substr(a.filename, 1, 4) in ('PTCN')
              and (a.type is null or a.type = 'normal') 
           ) t
      where t.rm = 1) e
     on substr(a.invoice_date, 1, 10) = substr(e.invoice_date, 1, 10)
         and a.account_book_id = e.account_book_id
         and a.ta_id = e.ta_id

where (a.type is null or a.type = 'normal');
