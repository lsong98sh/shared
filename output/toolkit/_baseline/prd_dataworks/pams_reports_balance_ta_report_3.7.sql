--*****************************************
-- pams_reports_balance_ta_report_3.7
--*****************************************

--report 5, ta view
insert
overwrite table rws_pams_report_prd.dws_TA_account_balance_summary_report_for_ARaccount_TA partition (ds)
select to_date(a.transaction_date, 'yyyy-mm-dd') as transaction_date
     , a.transaction_month
     , b.pre_balance                             as opening_balance
     , a.payment
     , a.utilized_amount
     , c.CUR_BALANCE                             as closing_balance
     , case when length(a.credit_limit) = 0 then null else a.credit_limit end
     , a.ta_id                                   as main_ta_id
     , getdate()                                 as create_time
     , getdate()                                 as update_time
     , a.company_name                            as customer_name
     , a.ta_id                                   as pams_customer_id
     , a.Sales_Update
     --,${bizdate}
     , a.ds
from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
           , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
           , a.ta_id
           , a.company_name
           , sum(
            case
                when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
                    then a.charge
                else 0
                end
             )                                                                as payment
           , sum(
            case
                when a.TRAN_TYPE in ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED')
                    then a.charge
                when a.TRAN_TYPE in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
                    then a.charge * -1
                else 0
                end
             )                                                                as utilized_amount
           , sum(
            case
                when a.TRAN_TYPE = 'REFRESH'
                    then a.cur_balance - a.pre_balance
                else 0
                end
             )                                                                as Sales_Update
           , a.credit_limit
           , a.ds
      from rws_pams_report_prd.fct_acct_book_flow_di a
      where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
        and a.status = 'A'
        and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
        --and     a.ds >= '20100101'
        --and     a.ds <= '20290909'
        and a.ds = '100031'
      group by substr(a.STATUS_TIME, 1, 10)
             , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')
             , a.ta_id
             , a.company_name
             , a.credit_limit
             , a.ds) a
         left join
     (select transaction_date
           , transaction_month
           , ta_id
           , company_name
           , credit_limit
           , PRE_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
                 , a.ta_id
                 , a.company_name
                 , a.credit_limit
                 , a.PRE_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,to_char(to_date(a.STATUS_TIME,'yyyy-mm-dd hh:mi:ss'),'yyyymm')
                     ,a.ta_id
                     ,a.company_name
                     ,a.credit_limit
                     ORDER BY a.status_time asc
                         ,a.account_book_flow_id asc
                     ) RM
            from rws_pams_report_prd.fct_acct_book_flow_di a
            where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              --and     a.ds >= '20100101'
              --and     a.ds <= '20290909'
              and a.ds = '100031') t
      where rm = 1) b
     on a.transaction_date = b.transaction_date
         and a.transaction_month = b.transaction_month
         and nvl(a.ta_id, -1) = nvl(b.ta_id, -1)
         and nvl(a.company_name, -1) = nvl(b.company_name, -1)
         and nvl(a.credit_limit, 0) = nvl(b.credit_limit, 0)
         left join
     (select transaction_date
           , transaction_month
           , ta_id
           , company_name
           , credit_limit
           , CUR_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
                 , a.ta_id
                 , a.company_name
                 , a.credit_limit
                 , a.CUR_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,to_char(to_date(a.STATUS_TIME,'yyyy-mm-dd hh:mi:ss'),'yyyymm')
                     ,a.ta_id
                     ,a.company_name
                     ,a.credit_limit
                     ORDER BY a.status_time desc
                         ,a.account_book_flow_id desc
                     ) RM
            from rws_pams_report_prd.fct_acct_book_flow_di a
            where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              --and     a.ds >= '20100101'
              --and     a.ds <= '20290909'
              and a.ds = '100031') t
      where rm = 1) c
     on a.transaction_date = c.transaction_date
         and a.transaction_month = c.transaction_month
         and nvl(a.ta_id, -1) = nvl(c.ta_id, -1)
         and nvl(a.company_name, -1) = nvl(c.company_name, -1)
         and nvl(a.credit_limit, 0) = nvl(c.credit_limit, 0);

--report 6, ta view
insert
overwrite table rws_pams_report_prd.dws_TA_account_balance_summary_report_for_eWallet_TA partition (ds)
select NULLIF(a.transaction_date, '')
     , a.transaction_month
     , b.pre_balance                                                         as opening_balance
     , a.payment
     , a.utilized_amount
     , c.CUR_BALANCE                                                         as closing_balance
     , decode(a.ewallet_fixed_threshold, '', '0', a.ewallet_fixed_threshold) as threshold
     , a.ta_id                                                               as main_ta_id
     , getdate()                                                             as create_time
     , getdate()                                                             as update_time
     , a.company_name                                                        as customer_name
     , a.ta_id                                                               as pams_customer_id
     --,${bizdate}
     , a.ds
from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
           , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
           , a.ta_id
           , a.company_name
           , sum(
            case
                when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
                    then a.charge
                else 0
                end
             )                                                                as payment
           , sum(
            case
                when a.TRAN_TYPE in ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED')
                    then a.charge
                when a.TRAN_TYPE in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
                    then a.charge * -1
                else 0
                end
             )                                                                as utilized_amount
           , a.ewallet_fixed_threshold
           , a.ds
      from rws_pams_report_prd.fct_acct_book_flow_di_update_transaction_date a
      where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
        and a.status = 'A'
        and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
        --and     a.ds >= '20100101'
        --and     a.ds <= '20290909'
        and a.ds = '100031'
      group by substr(a.STATUS_TIME, 1, 10)
             , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')
             , a.ta_id
             , a.company_name
             , a.ewallet_fixed_threshold
             , a.ds) a
         left join
     (select transaction_date
           , transaction_month
           , ta_id
           , company_name
           , ewallet_fixed_threshold
           , PRE_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
                 , a.ta_id
                 , a.company_name
                 , a.ewallet_fixed_threshold
                 , a.PRE_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,to_char(to_date(a.STATUS_TIME,'yyyy-mm-dd hh:mi:ss'),'yyyymm')
                     ,a.ta_id
                     ,a.company_name
                     ,a.ewallet_fixed_threshold
                     ORDER BY a.status_time asc
                         ,a.account_book_flow_id asc
                     ) RM
            from rws_pams_report_prd.fct_acct_book_flow_di_update_transaction_date a
            where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              --and     a.ds >= '20100101'
              --and     a.ds <= '20290909'
              and a.ds = '100031') t
      where rm = 1) b
     on a.transaction_date = b.transaction_date
         and a.transaction_month = b.transaction_month
         and nvl(a.ta_id, -1) = nvl(b.ta_id, -1)
         and nvl(a.company_name, -1) = nvl(b.company_name, -1)
         and nvl(a.ewallet_fixed_threshold, 0) = nvl(b.ewallet_fixed_threshold, 0)
         left join
     (select transaction_date
           , transaction_month
           , ta_id
           , company_name
           , ewallet_fixed_threshold
           , CUR_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
                 , a.ta_id
                 , a.company_name
                 , a.ewallet_fixed_threshold
                 , a.CUR_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,to_char(to_date(a.STATUS_TIME,'yyyy-mm-dd hh:mi:ss'),'yyyymm')
                     ,a.ta_id
                     ,a.company_name
                     ,a.ewallet_fixed_threshold
                     ORDER BY a.status_time desc
                         ,a.account_book_flow_id desc
                     ) RM
            from rws_pams_report_prd.fct_acct_book_flow_di_update_transaction_date a
            where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              --and     a.ds >= '20100101'
              --and     a.ds <= '20290909'
              and a.ds = '100031') t
      where rm = 1) c
     on a.transaction_date = c.transaction_date
         and a.transaction_month = c.transaction_month
         and nvl(a.ta_id, -1) = nvl(c.ta_id, -1)
         and nvl(a.company_name, -1) = nvl(c.company_name, -1)
         and nvl(a.ewallet_fixed_threshold, 0) = nvl(c.ewallet_fixed_threshold, 0);


--report 7, ta view
insert
overwrite table rws_pams_report_prd.dws_TA_account_balance_detail_report_for_AR_account_TA partition (ds)
select NULLIF(substr(a.STATUS_TIME, 1, 10), '')                         as transaction_date
     , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
     , case
           when a.tran_type = 'COMMISSION_KICK_BACK'
               then 'Fixed Commission Payout'
           when a.tran_type = 'COMMISSION_KICK_BACK_REDRESSED'
               then 'Fixed Commission Payout Redressed'
           when a.tran_type = 'COMMISSION_RETURN'
               then 'Fixed Commission Return'
           when a.tran_type = 'COMMISSION_KICK_BACK_REVERSAL'
               then 'Fixed Commission Payout Reversal'
           when a.tran_type = 'OFFLINE_TOPUP' and a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
               then 'OFFLINE_PAYMENT'
           when a.trans_status = 'ArchiveFailed' and a.tran_type = 'BOOKING_ORDER'
               then 'ArchiveFailed Booking'
           when a.trans_status = 'ArchiveFailed' and a.tran_type = 'REFUND'
               then 'ArchiveFailed Refund'
           else a.tran_type
    end                                                                 as transaction_type
     , NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  else a.CREATE_TIME
                  end, '')                                              as invoice_date
     , case
           when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then a.invoice_no
           when a.TRAN_TYPE = 'REFUND'
               then a.REFUND_RwsReferenceNo
           when a.TRAN_TYPE = 'BOOKING_ORDER'
               then a.RwsReferenceNo
           when a.TRAN_TYPE in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.filename
           else a.RwsReferenceNo
    end                                                                 as invoice_number
     , a.order_no                                                       as pams_order_no
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then 0
           else a.BEF_GST_AMOUNT
           end                                                          as invoice_amount_exc_gst
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then 0
           else a.GST_AMOUNT
           end                                                          as invoice_gst_amount
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then 0
           when a.tran_type = 'REFRESH'
               then null
           else a.CHARGE
           end                                                          as invoice_amount_inc_gst
     , case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then a.external_order_no
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then a.reference_no
           else ''
    end                                                                 as ta_reference_no
     , a.ta_id                                                          as main_ta_id
     , getdate()                                                        as create_time
     , getdate()                                                        as update_time
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.bef_gst_amount
           else 0
           end                                                          as commission_amount_exc_gst
     -- (nvl(a.commission_fee_amount,0) - nvl(commission_tax_amount,0)) as commission_amount_exc_gst
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.gst_amount
           else 0
           end                                                          as commission_gst_amount
     -- nvl(a.commission_tax_amount,0) as commission_gst_amount
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.charge
           else 0
           end                                                          as commission_amount_inc_gst
     -- nvl(a.commission_fee_amount,0) as commission_amount_inc_gst
     , a.PRE_BALANCE                                                    as opening_balance
     , case
           when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then a.charge
           else null
    end                                                                 as payment
     , a.CUR_BALANCE                                                    as closing_balance
     , decode(a.ar_fixed_threshold, '', '0', a.ar_fixed_threshold)      as threshold
     , decode(a.credit_limit, '', '0', a.credit_limit)                  as credit_limit
     , a.company_name                                                   as customer_name
     , a.ta_id                                                          as pams_customer_id
     --,${bizdate}
     , case
           when a.TRAN_TYPE = 'REFRESH'
               then a.cur_balance - a.pre_balance
           else 0
    end                                                                 as Sales_Update
     , a.account_book_flow_id
     , g.relation_No
     , concat(f.gst_rate, '%')                                             gst_rate
     , a.ds
from rws_pams_report_prd.fct_acct_book_flow_di a
         left join
     (select distinct filename, relation_no
      from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge) g
     on a.filename = g.filename
         left join (select order_No, max(gst_rate) gst_rate, ds
                    from rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp
                    group by order_No, ds) f
                   on a.order_No = f.order_NO


where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
  and a.status = 'A'
  and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
  and (a.tran_type not in
       ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
    or (a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                        'COMMISSION_KICK_BACK_REVERSAL') and a.commission_flag = 'Y')
    )
--and     a.ds >= '20100101'
--and     a.ds <= '20290909';
  and a.ds = '100031';


--report 8, ta view
insert
overwrite table rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet_TA partition (ds)
select NULLIF(f1.trans_time, '')
     , NULLIF(substr(a.STATUS_TIME, 1, 10), '')                              as transaction_date
     , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')      as transaction_month
     , case
           when a.tran_type = 'COMMISSION_KICK_BACK'
               then 'Fixed Commission Payout'
           when a.tran_type = 'COMMISSION_KICK_BACK_REDRESSED'
               then 'Fixed Commission Payout Redressed'
           when a.tran_type = 'COMMISSION_RETURN'
               then 'Fixed Commission Return'
           when a.tran_type = 'COMMISSION_KICK_BACK_REVERSAL'
               then 'Fixed Commission Payout Reversal'
           when a.trans_status = 'ArchiveFailed' and a.tran_type = 'BOOKING_ORDER'
               then 'ArchiveFailed Booking'
           when a.trans_status = 'ArchiveFailed' and a.tran_type = 'REFUND'
               then 'ArchiveFailed Refund'
           else a.tran_type
    end                                                                      as transaction_type
     , NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  else a.CREATE_TIME
                  end, '')                                                   as invoice_date
     , case
           when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then a.invoice_no
           when a.TRAN_TYPE = 'REFUND'
               then a.REFUND_RwsReferenceNo
           when a.TRAN_TYPE = 'BOOKING_ORDER'
               then a.RwsReferenceNo
           when a.TRAN_TYPE in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.filename
           else a.RwsReferenceNo
    end                                                                      as invoice_number
     , a.order_no                                                            as pams_order_no
     , a.GALAXY_ORDER_NO
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then 0
           else a.BEF_GST_AMOUNT
           end                                                               as invoice_amount_exc_gst
     -- (a.fee_net_amount - a.tax_amount) as invoice_amount_exc_gst
     --,a.BEF_GST_AMOUNT as invoice_amount_exc_gst
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then 0
           else a.GST_AMOUNT
           end                                                               as invoice_gst_amount
     -- a.tax_amount as invoice_gst_amount
     --,a.GST_AMOUNT as invoice_gst_amount
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then 0
           else a.CHARGE
           end                                                               as invoice_amount_inc_gst
     -- a.fee_net_amount as invoice_amount_inc_gst
     --,a.CHARGE as invoice_amount_inc_gst
     , case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then a.external_order_no
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then a.reference_no
           else ''
    end                                                                      as ta_reference_no
     , a.ta_id                                                               as main_ta_id
     , getdate()                                                             as create_time
     , getdate()                                                             as update_time
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.bef_gst_amount
           else 0
           end                                                               as commission_amount_exc_gst
     -- (nvl(a.commission_fee_amount,0) - nvl(commission_tax_amount,0)) as commission_amount_exc_gst
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.gst_amount
           else 0
           end                                                               as commission_gst_amount
     -- nvl(a.commission_tax_amount,0) as commission_gst_amount
     , case
           when a.tran_type in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
               then -1
           when a.tran_type in
                ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then 1
           else 1
           end
    *
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.charge
           else 0
           end                                                               as commission_amount_inc_gst
     -- nvl(a.commission_fee_amount,0) as commission_amount_inc_gst
     , a.CUR_BALANCE                                                         as closing_balance
     , decode(a.ewallet_fixed_threshold, '', '0', a.ewallet_fixed_threshold) as threshold
     , a.PRE_BALANCE                                                         as opening_balance
     , a.company_name                                                        as customer_name
     , a.ta_id                                                               as pams_customer_id
     , a.account_book_flow_id
     , case
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.admin_fee_invoice_no is not null
               and a.invoice_no is not null --取admin_fee_invoice_no 与invoice_no 联起来
               then a.admin_fee_invoice_no || '/' || a.invoice_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.invoice_no is not null
               then a.invoice_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.admin_fee_invoice_no is not null
               then a.admin_fee_invoice_no
           else ''
    end                                                                         tax_invoice_or_credit_note_no
     , a.Admin_Fee
     , a.Admin_Fee_before_GST
     , a.Admin_Fee_GST_Amount
     --,${bizdate}
     , g.relation_no
     , concat(f.gst_rate, '%')                                                  gst_rate
     , a.ds
from rws_pams_report_prd.fct_acct_book_flow_di a
         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f1
                   on a.order_No = f1.order_No
         left join
     (select distinct filename, relation_no
      from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a) g
     on a.filename = g.filename
         left join (select order_No, max(gst_rate) gst_rate, ds
                    from rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp
                    group by order_No, ds) f
                   on case
                          when a.tran_type in
                               ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL', 'OFFLINE_TOPUP',
                                'ONLINE_TOPUP')
                              then a.invoice_no
                          else a.order_No end = f.order_No

where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
  and a.status = 'A'
  and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
  and (a.tran_type not in
       ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
    or (a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                        'COMMISSION_KICK_BACK_REVERSAL') and a.commission_flag = 'Y')
    )
--and     a.ds >= '20100101'
--and     a.ds <= '20290909';
  and a.ds = '100031';

--report 9, ta view
insert
overwrite table rws_pams_report_prd.dws_Tax_Invoice_Listing_Report_TA partition (ds)
select NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  else a.CREATE_TIME
                  end, '')                                              as invoice_date
     , case
           when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               then a.invoice_no
           else a.source_invoice_no
    end                                                                 as invoice_number
     , a.BEF_GST_AMOUNT                                                 as invoice_amount_exc_gst
     --,a.tax_amount as invoice_gst_amount
     , a.GST_AMOUNT                                                     as invoice_gst_amount
     --,a.fee_net_amount as invoice_amount_inc_gst
     , a.CHARGE                                                         as invoice_amount_inc_gst
     , NULLIF(case
                  when a.TRAN_TYPE = 'ONLINE_TOPUP'
                      then a.create_time
                  else a.SOURCE_TRANSACTION_TIME
                  end, '')                                              as payment_date
     , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as payment_month
     , case
           when a.TRAN_TYPE = 'ONLINE_TOPUP'
               then 'Credit Card'
           else a.payment_mode
    end                                                                 as payment_type
     , a.TRANSACTION_ID                                                 as payment_id
     , case
           when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then a.TOPUP_MPGS_ORDER_ID
           else a.MPGS_ORDER_ID
    end                                                                 as payment_reference_id
     , a.ta_id                                                          as main_ta_id
     , getdate()                                                        as create_time
     , getdate()                                                        as update_time
     , case
           when a.TRAN_TYPE = 'OFFLINE_E_WALLET_WITHDRAWAL'
               then 'OFFLINE_WITHDRAWAL'
           when a.TRAN_TYPE = 'ONLINE_E_WALLET_WITHDRAWAL'
               then 'ONLINE_WITHDRAWAL'
           else a.tran_type end                                         as type
     , a.company_name                                                   as customer_name
     , a.ta_id                                                          as pams_customer_id
     , case
           when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then
               case
                   when a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
                       then a.peoplesoft_ar_account_id
                   when a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
                       then a.peoplesoft_ewallet_id
                   else ''
                   end || ' - Top up prepayment for ' ||
               decode(substr(a.create_time, 6, 2), '01', 'Jan', '02', 'Feb', '03', 'Mar', '04', 'Apr', '05', 'May',
                      '06', 'Jun'
                   , '07', 'Jul', '08', 'Aug', '09', 'Sep', '10', 'Oct', '11', 'Nov', '12', 'Dec') || ' ' ||
               substr(a.create_time, 1, 4)
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               then a.peoplesoft_ewallet_id || ' - Withdrawal for ' ||
                    decode(substr(a.create_time, 6, 2), '01', 'Jan', '02', 'Feb', '03', 'Mar', '04', 'Apr', '05', 'May',
                           '06', 'Jun'
                        , '07', 'Jul', '08', 'Aug', '09', 'Sep', '10', 'Oct', '11', 'Nov', '12', 'Dec') || ' ' ||
                    substr(a.create_time, 1, 4)
           else a.SOURCE_TRANSACTION_DESC
    end                                                                 as item_description
     , cast(round(cast(b.gst_rate as double)) as int) || '%'            as gst_rate
     , null                                                             as incentive_amount_exc_gst
     , null                                                             as incentive_gst_amount
     , null                                                             as incentive_amount_inc_gst
     , a.account_book_flow_id
     --,${bizdate}
     , a.ds
from rws_pams_report_prd.fct_acct_book_flow_di a
         left outer join
     (select order_No, max(gst_rate) gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp
      group by order_No, ds) b
     on case
            when a.ds <> '100031'
                then '100031'
            else '100031'
            end = b.ds
         and case
                 when a.tran_type in
                      ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL', 'OFFLINE_TOPUP', 'ONLINE_TOPUP')
                     then a.invoice_no
                 else a.order_No end = b.order_No
where a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP', 'OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
  and a.CHARGE <> 0
  and a.BEF_GST_AMOUNT <> 0
  and a.status = 'A'
--and     a.ds >= '20100101'
--and     a.ds <= '20290909'
  and a.ds = '100031'
union all
select NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  else a.CREATE_TIME
                  end, '')                                              as invoice_date
     , case
           when a.TRAN_TYPE in ('ONLINE_TOPUP')
               then a.invoice_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL') and a.admin_fee is not null
               then a.admin_fee_invoice_no
           else a.source_invoice_no
    end                                                                 as invoice_number
     , a.Admin_Fee_before_GST                                           as invoice_amount_exc_gst
     --,a.tax_amount as invoice_gst_amount
     , a.Admin_Fee_GST_Amount                                           as invoice_gst_amount
     --,a.fee_net_amount as invoice_amount_inc_gst
     , a.Admin_Fee                                                      as invoice_amount_inc_gst
     , NULLIF(case
                  when a.TRAN_TYPE = 'ONLINE_TOPUP'
                      then a.create_time
                  else a.SOURCE_TRANSACTION_TIME
                  end, '')                                              as payment_date
     , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as payment_month
     , case
           when a.TRAN_TYPE = 'ONLINE_TOPUP'
               then 'Credit Card'
           else a.payment_mode
    end                                                                 as payment_type
     , a.TRANSACTION_ID                                                 as payment_id
     , case
           when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then a.TOPUP_MPGS_ORDER_ID
           else a.MPGS_ORDER_ID
    end                                                                 as payment_reference_id
     , a.ta_id                                                          as main_ta_id
     , getdate()                                                        as create_time
     , getdate()                                                        as update_time

     , case
           when a.TRAN_TYPE = 'OFFLINE_E_WALLET_WITHDRAWAL'
               then 'OFFLINE_WITHDRAWAL'
           when a.TRAN_TYPE = 'ONLINE_E_WALLET_WITHDRAWAL'
               then 'ONLINE_WITHDRAWAL'
           else a.tran_type end                                         as type
     , a.company_name                                                   as customer_name
     , a.ta_id                                                          as pams_customer_id
     , case
           when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then
               case
                   when a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
                       then a.peoplesoft_ar_account_id
                   when a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
                       then a.peoplesoft_ewallet_id
                   else ''
                   end || ' - Top up prepayment for ' ||
               decode(substr(a.create_time, 6, 2), '01', 'Jan', '02', 'Feb', '03', 'Mar', '04', 'Apr', '05', 'May',
                      '06', 'Jun'
                   , '07', 'Jul', '08', 'Aug', '09', 'Sep', '10', 'Oct', '11', 'Nov', '12', 'Dec') || ' ' ||
               substr(a.create_time, 1, 4)
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               then a.peoplesoft_ewallet_id || ' - Withdrawal admin fee for ' ||
                    decode(substr(a.create_time, 6, 2), '01', 'Jan', '02', 'Feb', '03', 'Mar', '04', 'Apr', '05', 'May',
                           '06', 'Jun'
                        , '07', 'Jul', '08', 'Aug', '09', 'Sep', '10', 'Oct', '11', 'Nov', '12', 'Dec') || ' ' ||
                    substr(a.create_time, 1, 4)
           else a.SOURCE_TRANSACTION_DESC
    end                                                                 as item_description
     , cast(round(cast(b.gst_rate as double)) as int) || '%'            as gst_code
     , null                                                             as incentive_amount_exc_gst
     , null                                                             as incentive_gst_amount
     , null                                                             as incentive_amount_inc_gst
     , a.account_book_flow_id
     --,${bizdate}
     , a.ds
from rws_pams_report_prd.fct_acct_book_flow_di a
         left outer join
     (select order_No, max(gst_rate) gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp
      group by order_No, ds) b
     on case
            when a.ds <> '100031'
                then '100031'
            else '100031'
            end = b.ds
         and case
                 when a.tran_type in
                      ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL', 'OFFLINE_TOPUP', 'ONLINE_TOPUP')
                     then a.invoice_no
                 else a.order_No end = b.order_No
where a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
  and a.CHARGE <> 0
  and a.admin_fee is not null -- 拆分withdrawalI 与 admin_fee 原来是一条长记录，拆分成两条
  and a.BEF_GST_AMOUNT <> 0
  and a.status = 'A'
--and     a.ds >= '20100101'
--and     a.ds <= '20290909'
  and a.ds = '100031';


--add the sepcial order for pams issue data on 22 Feb 2022
--dws_TA_account_balance_detail_report_for_eWallet_ta
insert into table rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet_ta partition(ds)
select '2021-11-19',
       '2021-11-22',
       '202111',
       'Fixed Commission Return',
       '2021-11-22 16:22:39',
       'PFCN0000000672',
       'BME211119001306',
       '5495662',
       '0',
       '0',
       '0',
       '211122162201213618006',
       '33',
       '2022-02-22 05:19:51',
       '2022-02-22 05:19:51',
       '-110.4',
       '-7.68',
       '-118.08',
       '105940.5',
       '2000',
       '106058.6',
       'Globaltix Pte Ltd',
       '33',
       '213724',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       '100031';
--need to adjust the PFCN to NEW ONE
insert into table rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet_ta partition(ds)
select '2021-11-19',
       '2022-02-22',
       '202202',
       'Fixed Commission Payout',
       '2022-02-22 16:22:39',
       'PFC0000001447',
       'BME211119001306',
       '5495662',
       '0',
       '0',
       '0',
       '211122162201213618006',
       '33',
       '2022-02-22 05:19:51',
       '2022-02-22 05:19:51',
       '110.4',
       '7.68',
       '118.08',
       '105940.5',
       '2000',
       '106058.6',
       'Globaltix Pte Ltd',
       '33',
       '213724',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       '100031';


--lili
drop table if EXISTS rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta_spec_fix;
create table if not EXISTS rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta_spec_fix like rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta;


insert into table rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta_spec_fix partition(ds)
select '2021-12-09',
       '2022-02-14',
       '202202',
       'Fixed Commission Payout',
       '2022-02-14 14:36:59',
       'PFC0000000802/PFC0000001363',
       'BME211209002678',
       '5571558',
       '0',
       '0',
       '0',
       null,
       '1',
       '2022-02-17 21:19:51',
       '2022-02-17 21:19:51',
       '25.23',
       '1.77',
       '27',
       '672936',
       '0',
       '672909',
       '707-Inc Great Excursion Travel Pte Ltd',
       '1',
       '300671',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       '100031';


insert into table rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta_spec_fix partition(ds)
select '2021-12-13',
       '2022-02-14',
       '202202',
       'Fixed Commission Payout',
       '2022-02-14 14:36:59',
       'PFC0000001363',
       'BME211213000261',
       '5588708',
       '0',
       '0',
       '0',
       null,
       '1',
       '2022-02-17 21:19:51',
       '2022-02-17 21:19:51',
       '16.82',
       '1.18',
       '18',
       '658020',
       '0',
       '658002',
       '707-Inc Great Excursion Travel Pte Ltd',
       '1',
       '326870',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       '100031';

insert into table rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta_spec_fix partition(ds)
select '2021-12-13',
       '2021-12-14',
       '202112',
       'Fixed Commission Return',
       '2021-12-15 14:39:01',
       'PFCN0000000830/PFCN0000001364',
       'BME211213001530',
       '5571558',
       '0',
       '0',
       '0',
       null,
       '1',
       '2022-02-17 21:19:51',
       '2022-02-17 21:19:51',
       '-25.23',
       '-1.77',
       '-27',
       '658191',
       '0',
       '658218',
       '707-Inc Great Excursion Travel Pte Ltd',
       '1',
       '326678',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       '100031';

insert into table rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta_spec_fix partition(ds)
select '2021-12-13',
       '2022-02-14',
       '202202',
       'Fixed Commission Payout',
       '2022-02-14 14:36:59',
       'PFC0000000829',
       'BME211213000261',
       '5588708',
       '0',
       '0',
       '0',
       null,
       '1',
       '2022-02-17 21:19:51',
       '2022-02-17 21:19:51',
       '16.82',
       '1.18',
       '18',
       '658020',
       '0',
       '658002',
       '707-Inc Great Excursion Travel Pte Ltd',
       '1',
       '326870',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       '100031';
--need to adjust the PFCN to NEW ONE
insert into table rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta_spec_fix partition(ds)
select '2021-12-13',
       '2022-02-22',
       '202202',
       'Fixed Commission Return',
       '2022-02-22 14:36:59',
       'PFCN0000001446',
       'BME211213000261',
       '5588708',
       '0',
       '0',
       '0',
       null,
       '1',
       '2022-02-17 21:19:51',
       '2022-02-17 21:19:51',
       '-16.82',
       '-1.18',
       '-18',
       '658020',
       '0',
       '658002',
       '707-Inc Great Excursion Travel Pte Ltd',
       '1',
       '326870',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       '100031';


insert
overwrite table rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta partition(ds)
select *
from rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta
where (pams_order_No not in ('BME211209002678', 'BME211213001530', 'BME211213000261')
    or pams_order_No is null)
  and ds <> -1
union all
select *
from rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta
where pams_order_No in ('BME211209002678', 'BME211213001530', 'BME211213000261')
  and transaction_type not in ('Fixed Commission Payout', 'Fixed Commission Return')
  and ds <> -1
union all
select *
from rws_pams_report_prd.dws_ta_account_balance_detail_report_for_eWallet_ta_spec_fix
where ds <> -1;
