--*****************************************
-- pams_reports_balance_report_3.3.1
-- report 5, 6, 7, 8

--upd 2020-12-18 可能由于dataphin版本变更，代码文件突然不能保存和执行，所以将3.3 拆分成3.3.1和3.3.2
--*****************************************

--report 5
insert
overwrite table rws_pams_report_prd.dws_TA_account_balance_summary_report_for_ARaccount partition (ds)
select to_date(a.transaction_date, 'yyyy-mm-dd') as transaction_date
     , a.transaction_month
     , a.company_name
     , a.customer_group
     , a.DICT_NAME_CustomerGroup
     , a.category
     , a.DICT_NAME_Category
     , a.peoplesoft_ar_account_id
     , a.ta_id                                   as pams_customer_id
     , b.pre_balance                             as opening_balance
     , a.payment
     , a.utilized_amount
     , c.CUR_BALANCE                             as closing_balance
     , case
           when length(a.ar_fixed_threshold) = 0
               then null
           else a.ar_fixed_threshold end            ar_fixed_threshold
     , case
           when length(a.credit_limit) = 0
               then null
           else a.credit_limit end                  credit_limit
     , a.ta_id                                   as main_ta_id
     , getdate()                                 as create_time
     , getdate()                                 as update_time
     , a.Sales_Update
     --,${bizdate}
     , '100031'
from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
           , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
           , a.company_name
           , a.customer_group
           , a.DICT_NAME_CustomerGroup
           , a.category
           , a.DICT_NAME_Category
           , a.peoplesoft_ar_account_id
           , a.ta_id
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
           , a.ar_fixed_threshold
           , a.credit_limit
      from rws_pams_report_prd.fct_acct_book_flow_di a
      where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
        and a.status = 'A'
        and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
        --and     a.ds >= '20100101'
        --and     a.ds <= '20290909'
        and a.ds = '100031'
      group by substr(a.STATUS_TIME, 1, 10)
             , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')
             , a.company_name
             , a.customer_group
             , a.DICT_NAME_CustomerGroup
             , a.category
             , a.DICT_NAME_Category
             , a.peoplesoft_ar_account_id
             , a.ta_id
             , a.ar_fixed_threshold
             , a.credit_limit) a
         left join
     (select transaction_date
           , transaction_month
           , company_name
           , customer_group
           , DICT_NAME_CustomerGroup
           , category
           , DICT_NAME_Category
           , peoplesoft_ar_account_id
           , ta_id
           , ar_fixed_threshold
           , credit_limit
           , PRE_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
                 , a.company_name
                 , a.customer_group
                 , a.DICT_NAME_CustomerGroup
                 , a.category
                 , a.DICT_NAME_Category
                 , a.peoplesoft_ar_account_id
                 , a.ta_id
                 , a.ar_fixed_threshold
                 , a.credit_limit
                 , a.PRE_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,to_char(to_date(a.STATUS_TIME,'yyyy-mm-dd hh:mi:ss'),'yyyymm')
                     ,a.company_name
                     ,a.customer_group
                     ,a.DICT_NAME_CustomerGroup
                     ,a.category
                     ,a.DICT_NAME_Category
                     ,a.peoplesoft_ar_account_id
                     ,a.ta_id
                     ,a.ar_fixed_threshold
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
         and nvl(a.company_name, -1) = nvl(b.company_name, -1)
         and nvl(a.customer_group, -1) = nvl(b.customer_group, -1)
         and nvl(a.DICT_NAME_CustomerGroup, -1) = nvl(b.DICT_NAME_CustomerGroup, -1)
         and nvl(a.category, -1) = nvl(b.category, -1)
         and nvl(a.DICT_NAME_Category, -1) = nvl(b.DICT_NAME_Category, -1)
         and nvl(a.peoplesoft_ar_account_id, 0) = nvl(b.peoplesoft_ar_account_id, 0)
         and nvl(a.ta_id, -1) = nvl(b.ta_id, -1)
         and nvl(a.ar_fixed_threshold, 0) = nvl(b.ar_fixed_threshold, 0)
         and nvl(a.credit_limit, 0) = nvl(b.credit_limit, 0)
         left join
     (select transaction_date
           , transaction_month
           , company_name
           , customer_group
           , DICT_NAME_CustomerGroup
           , category
           , DICT_NAME_Category
           , peoplesoft_ar_account_id
           , ta_id
           , ar_fixed_threshold
           , credit_limit
           , CUR_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
                 , a.company_name
                 , a.customer_group
                 , a.DICT_NAME_CustomerGroup
                 , a.category
                 , a.DICT_NAME_Category
                 , a.peoplesoft_ar_account_id
                 , a.ta_id
                 , a.ar_fixed_threshold
                 , a.credit_limit
                 , a.CUR_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,to_char(to_date(a.STATUS_TIME,'yyyy-mm-dd hh:mi:ss'),'yyyymm')
                     ,a.company_name
                     ,a.customer_group
                     ,a.DICT_NAME_CustomerGroup
                     ,a.category
                     ,a.DICT_NAME_Category
                     ,a.peoplesoft_ar_account_id
                     ,a.ta_id
                     ,a.ar_fixed_threshold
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
         and nvl(a.company_name, -1) = nvl(c.company_name, -1)
         and nvl(a.customer_group, -1) = nvl(c.customer_group, -1)
         and nvl(a.DICT_NAME_CustomerGroup, -1) = nvl(c.DICT_NAME_CustomerGroup, -1)
         and nvl(a.category, -1) = nvl(c.category, -1)
         and nvl(a.DICT_NAME_Category, -1) = nvl(c.DICT_NAME_Category, -1)
         and nvl(a.peoplesoft_ar_account_id, 0) = nvl(c.peoplesoft_ar_account_id, 0)
         and nvl(a.ta_id, -1) = nvl(c.ta_id, -1)
         and nvl(a.ar_fixed_threshold, 0) = nvl(c.ar_fixed_threshold, 0)
         and nvl(a.credit_limit, 0) = nvl(c.credit_limit, 0);

--report 6
insert
overwrite table rws_pams_report_prd.dws_TA_account_balance_summary_report_for_eWallet partition (ds)
select NULLIF(a.transaction_date, '')
     , a.transaction_month
     , a.company_name
     , a.customer_group
     , a.DICT_NAME_CustomerGroup
     , a.category
     , a.DICT_NAME_Category
     , a.peoplesoft_ewallet_id                                               as people_soft_customer_id
     , a.ta_id                                                               as pams_customer_id
     , b.pre_balance                                                         as opening_balance
     , a.payment
     , a.utilized_amount
     , c.CUR_BALANCE                                                         as closing_balance
     --,nvl(a.ar_fixed_threshold,-1)
     , decode(a.ewallet_fixed_threshold, '', '0', a.ewallet_fixed_threshold) as threshold
     , a.ta_id                                                               as main_ta_id
     , getdate()                                                             as create_time
     , getdate()                                                             as update_time
     --,${bizdate}
     , '100031'
from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
           , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
           , a.company_name
           , a.customer_group
           , a.DICT_NAME_CustomerGroup
           , a.category
           , a.DICT_NAME_Category
           , a.peoplesoft_ewallet_id
           , a.ta_id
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
                -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
                when a.TRAN_TYPE in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL',
                                     'OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
                    then a.charge * -1
                else 0
                end
             )                                                                as utilized_amount
           , a.ewallet_fixed_threshold
      from rws_pams_report_prd.fct_acct_book_flow_di_update_transaction_date a
      where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
        and a.status = 'A'
        and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
        --and     a.ds >= '20100101'
        --and     a.ds <= '20290909'
        and a.ds = '100031'
      group by substr(a.STATUS_TIME, 1, 10)
             , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')
             , a.company_name
             , a.customer_group
             , a.DICT_NAME_CustomerGroup
             , a.category
             , a.DICT_NAME_Category
             , a.peoplesoft_ewallet_id
             , a.ta_id
             , a.ewallet_fixed_threshold) a
         left join
     (select transaction_date
           , transaction_month
           , company_name
           , customer_group
           , DICT_NAME_CustomerGroup
           , category
           , DICT_NAME_Category
           , peoplesoft_ewallet_id
           , ta_id
           , ewallet_fixed_threshold
           , PRE_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
                 , a.company_name
                 , a.customer_group
                 , a.DICT_NAME_CustomerGroup
                 , a.category
                 , a.DICT_NAME_Category
                 , a.peoplesoft_ewallet_id
                 , a.ta_id
                 , a.ewallet_fixed_threshold
                 , a.PRE_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,to_char(to_date(a.STATUS_TIME,'yyyy-mm-dd hh:mi:ss'),'yyyymm')
                     ,a.company_name
                     ,a.customer_group
                     ,a.DICT_NAME_CustomerGroup
                     ,a.category
                     ,a.DICT_NAME_Category
                     ,a.peoplesoft_ewallet_id
                     ,a.ta_id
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
         and nvl(a.company_name, -1) = nvl(b.company_name, -1)
         and nvl(a.customer_group, -1) = nvl(b.customer_group, -1)
         and nvl(a.DICT_NAME_CustomerGroup, -1) = nvl(b.DICT_NAME_CustomerGroup, -1)
         and nvl(a.category, -1) = nvl(b.category, -1)
         and nvl(a.DICT_NAME_Category, -1) = nvl(b.DICT_NAME_Category, -1)
         and nvl(a.peoplesoft_ewallet_id, 0) = nvl(b.peoplesoft_ewallet_id, 0)
         and nvl(a.ta_id, -1) = nvl(b.ta_id, -1)
         and nvl(a.ewallet_fixed_threshold, 0) = nvl(b.ewallet_fixed_threshold, 0)
         left join
     (select transaction_date
           , transaction_month
           , company_name
           , customer_group
           , DICT_NAME_CustomerGroup
           , category
           , DICT_NAME_Category
           , peoplesoft_ewallet_id
           , ta_id
           , ewallet_fixed_threshold
           , CUR_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
                 , a.company_name
                 , a.customer_group
                 , a.DICT_NAME_CustomerGroup
                 , a.category
                 , a.DICT_NAME_Category
                 , a.peoplesoft_ewallet_id
                 , a.ta_id
                 , a.ewallet_fixed_threshold
                 , a.CUR_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,to_char(to_date(a.STATUS_TIME,'yyyy-mm-dd hh:mi:ss'),'yyyymm')
                     ,a.company_name
                     ,a.customer_group
                     ,a.DICT_NAME_CustomerGroup
                     ,a.category
                     ,a.DICT_NAME_Category
                     ,a.peoplesoft_ewallet_id
                     ,a.ta_id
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
         and nvl(a.company_name, -1) = nvl(c.company_name, -1)
         and nvl(a.customer_group, -1) = nvl(c.customer_group, -1)
         and nvl(a.DICT_NAME_CustomerGroup, -1) = nvl(c.DICT_NAME_CustomerGroup, -1)
         and nvl(a.category, -1) = nvl(c.category, -1)
         and nvl(a.DICT_NAME_Category, -1) = nvl(c.DICT_NAME_Category, -1)
         and nvl(a.peoplesoft_ewallet_id, 0) = nvl(c.peoplesoft_ewallet_id, 0)
         and nvl(a.ta_id, -1) = nvl(c.ta_id, -1)
         and nvl(a.ewallet_fixed_threshold, 0) = nvl(c.ewallet_fixed_threshold, 0);


--report 7
insert
overwrite table rws_pams_report_prd.dws_TA_account_balance_detail_report_for_AR_account partition (ds)
select NULLIF(substr(a.STATUS_TIME, 1, 10), '')                         as    transaction_date
     , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as    transaction_month
     , a.category
     , a.DICT_NAME_Category
     , a.company_name
     , a.customer_group
     , a.DICT_NAME_CustomerGroup
     , a.peoplesoft_ar_account_id
     , a.ta_id                                                          as    pams_customer_id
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
    end                                                                 as    transaction_type
     , NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  else a.CREATE_TIME
                  end, '')                                              as    invoice_date
     -- ,case when a.TRAN_TYPE in ('ONLINE_TOPUP','OFFLINE_TOPUP')
     --         then a.invoice_no
     --       when a.TRAN_TYPE = 'REFUND'
     --         then a.REFUND_RwsReferenceNo
     --       when a.TRAN_TYPE like '%COMMISSION%'
     --         then a.RwsReferenceNo
     --       else a.RwsReferenceNo
     --       end  as invoice_number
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
    end                                                                 as    invoice_number
     , a.order_no                                                       as    pams_order_no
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
           end                                                          as    invoice_amount_exc_gst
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
           end                                                          as    invoice_gst_amount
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
           when a.tran_type = 'REFRESH'
               then null
           else a.CHARGE
           end                                                          as    invoice_amount_inc_gst
     -- a.fee_net_amount as invoice_amount_inc_gst
     --,a.CHARGE as invoice_amount_inc_gst
     , case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then a.external_order_no
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then a.reference_no
           else ''
    end                                                                 as    ta_reference_no
     , a.ta_id                                                          as    main_ta_id
     , getdate()                                                        as    create_time
     , getdate()                                                        as    update_time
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
           end                                                          as    commission_amount_exc_gst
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
           end                                                          as    commission_gst_amount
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
           end                                                          as    commission_amount_inc_gst
     -- nvl(a.commission_fee_amount,0) as commission_amount_inc_gst
     , a.PRE_BALANCE                                                    as    opening_balance
     , case
           when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then a.charge
           else null
    end                                                                 as    payment
     , a.CUR_BALANCE                                                    as    closing_balance
     , decode(a.ar_fixed_threshold, '', '0', a.ar_fixed_threshold)      as    threshold
     , case when length(a.credit_limit) = 0 then null else a.credit_limit end credit_limit
     , case
           when a.TRAN_TYPE = 'REFRESH'
               then a.cur_balance - a.pre_balance
           else 0
    end                                                                 as    Sales_Update
     , a.account_book_flow_id
     --,${bizdate}
     , g.relation_no
     , concat(f.gst_rate, '%')                                                gst_rate
     , '100031'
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


--report 8
insert
overwrite table rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet partition (ds)
select NULLIF(f1.trans_time, '')
     , NULLIF(case
                  when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
                      then nvl(a.redressBCInPCC, substr(a.STATUS_TIME, 1, 10))
                  else substr(a.STATUS_TIME, 1, 10)
                  end, '')                                                   as transaction_date
     , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')      as transaction_month
     , a.company_name
     , a.customer_group
     , a.DICT_NAME_CustomerGroup
     , a.category
     , a.DICT_NAME_Category
     , a.peoplesoft_ewallet_id                                               as people_soft_customer_id
     , a.ta_id                                                               as pams_customer_id
     , a.galaxy_customer_id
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
           when a.tran_type = 'OFFLINE_E_WALLET_WITHDRAWAL'
               then 'OFFLINE_WITHDRAWAL'
           when a.tran_type = 'ONLINE_E_WALLET_WITHDRAWAL'
               then 'ONLINE_WITHDRAWAL'
           else a.tran_type
    end                                                                      as transaction_type
     , NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
                      then nvl(a.redressBCInPCC, a.CREATE_TIME)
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
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL') and
                a.admin_fee_invoice_no is not null
               and length(a.admin_fee_invoice_no) > 0
               then a.admin_fee_invoice_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL') and
                a.invoice_no is not null
               and length(a.invoice_no) > 0
               then a.invoice_no
           else a.RwsReferenceNo
    end                                                                      as invoice_number
     , a.order_no                                                            as pams_order_no
     , a.GALAXY_ORDER_NO
     -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
     , case
           when a.tran_type in
                ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL', 'OFFLINE_E_WALLET_WITHDRAWAL',
                 'ONLINE_E_WALLET_WITHDRAWAL')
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
     -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
     , case
           when a.tran_type in
                ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL', 'OFFLINE_E_WALLET_WITHDRAWAL',
                 'ONLINE_E_WALLET_WITHDRAWAL')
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
     -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
     , case
           when a.tran_type in
                ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL', 'OFFLINE_E_WALLET_WITHDRAWAL',
                 'ONLINE_E_WALLET_WITHDRAWAL')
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
     , a.account_book_flow_id
     , case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.tax_invoice_or_credit_note_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.admin_fee_invoice_no is not null and length(a.admin_fee_invoice_no) > 0
               and a.invoice_no is not null and length(a.invoice_no) > 0 --取admin_fee_invoice_no 与invoice_no 联起来
               then a.admin_fee_invoice_no || '/' || a.invoice_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.invoice_no is not null and length(a.invoice_no) > 0
               then a.invoice_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.admin_fee_invoice_no is not null and length(a.admin_fee_invoice_no) > 0
               then a.admin_fee_invoice_no
           else ''
    end                                                                      as tax_invoice_or_credit_note_no
     --,${bizdate}
     --2021-09-16 Admin fee新需求
     , a.admin_fee_invoice_no                                                as Tax_Invoice_Number
     , a.Admin_Fee
     , a.Admin_Fee_before_GST
     , a.Admin_Fee_GST_Amount
     , g.relation_no
     , concat(b.gst_rate, '%')                                                  gst_rate
     , '100031'
from rws_pams_report_prd.fct_acct_book_flow_di a
         left outer join
     (select order_No, max(gst_rate) gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp
      group by order_No, ds) b
     on case
            when a.tran_type in
                 ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL', 'OFFLINE_TOPUP', 'ONLINE_TOPUP')
                then a.invoice_no
            else a.order_No end = b.order_No

         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f1
                   on a.order_No = f1.order_No
         left join
     (select distinct filename, relation_no
      from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge) g
     on a.filename = g.filename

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
  and a.ds = '100031'
union all
select NULLIF(f1.trans_time, ''),
       NULLIF(transaction_date, ''),
       cast(transaction_month as string),
       customer_name,
       customer_group,
       customer_group_name,
       category_type,
       category_name,
       people_soft_customer_id,
       cast(pams_customer_id as bigint),
       galaxy_customer_id,
       transaction_type,
       NULLIF(invoice_date, ''),
       invoice_number,
       pams_order_no,
       GALAXY_ORDER_NO,
       invoice_amount_exc_gst,
       invoice_gst_amount,
       invoice_amount_inc_gst,
       ta_reference_no,
       cast(main_ta_id as bigint),
       getdate() as            create_time,
       getdate() as            update_time,
       commission_amount_exc_gst,
       commission_gst_amount,
       commission_amount_inc_gst,
       closing_balance,
       cast(threshold as string),
       opening_balance,
       account_book_flow_id,
       tax_invoice_or_credit_note_no
--2021-09-16 Admin fee新需求
        ,
       Tax_Invoice_Number,
       Admin_Fee,
       Admin_Fee_before_GST,
       Admin_Fee_GST_Amount,
       null                    relation_no,
       concat(b.gst_rate, '%') gst_rate,
       a.ds
from rws_pams_report_prd.report_ta_ewallet_account_balance_detail_support a
         left outer join
     (select order_No, max(gst_rate) gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp
      group by order_No, ds) b
     on a.pams_order_no = b.order_No
         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f1
                   on a.pams_order_no = f1.order_No
where a.ds = '100031';