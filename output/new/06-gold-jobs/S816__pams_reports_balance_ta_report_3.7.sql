-- ---------------------------------------------------------------------------
-- key      : S816
-- job      : pams_reports_balance_ta_report_3.7
-- layer    : gold
-- variant  : new
-- target(s): parms.gold_report_bmereport_report_ta_ar_account_balance_summary_ta, parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta, parms.gold_report_bmereport_report_ta_ar_account_balance_detail_ta, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta, parms.gold_report_bmereport_report_tax_invoice_ta, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta
-- baseline : dataworks-new/_parse/code/pams_reports_balance_ta_report_3.7.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'cte_insert': 5, 'trunc': 0, 'star': 5, 'datefunc': 40, 'pipes': 13, 'decode': 5, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 28, 'append_insert': 6, 'dropped_ddl': 1, 'create_like_skipped': 1}
-- ---------------------------------------------------------------------------
-- 列名对齐 : gold_report_bmereport_report_ta_ar_account_balance_summary_ta: 列数不匹配 n=15 契约=14(期望 13)，跳过; gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta: 列数不匹配 n=14 契约=13(期望 12)，跳过; gold_report_bmereport_report_ta_ar_account_balance_detail_ta: 列数不匹配 n=28 契约=28(期望 27)，跳过; gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta: 列数不匹配 n=32 契约=31(期望 30)，跳过; gold_report_bmereport_report_tax_invoice_ta: 列数不匹配 n=24 契约=24(期望 23)，跳过; silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix: no FROM
CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ar_account_balance_summary_ta USING DELTA AS
with arst_f as (
    select a.account_book_id
         , a.account_book_flow_id                                           as fid
         , a.STATUS_TIME                                                    as st
         , substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
         , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
         , a.ta_id
         , a.company_name
         , a.credit_limit
         , a.PRE_BALANCE
         , a.CUR_BALANCE
         , case
               when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
                   then a.charge
               else 0
        end                                                                 as pay
         , case
               when a.TRAN_TYPE in ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED')
                   then a.charge
               when a.TRAN_TYPE in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
                   then a.charge * -1
               else 0
        end                                                                 as util
         , case
               when a.TRAN_TYPE = 'REFRESH'
                   then a.cur_balance - a.pre_balance
               else 0
        end                                                                 as su
    from parms.silver_job_sit_fct_acct_book_flow_di a
    where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
      and a.status = 'A'
      and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
      and nvl(a.fin_system_rule, '#') <> 'FLIP' 
)
   , arst_w as (
    select arst_f.`account_book_id`, arst_f.`fid`, arst_f.`st`, arst_f.`transaction_date`, arst_f.`transaction_month`, arst_f.`ta_id`, arst_f.`company_name`, arst_f.`credit_limit`, arst_f.`PRE_BALANCE`, arst_f.`CUR_BALANCE`, arst_f.`pay`, arst_f.`util`, arst_f.`su`
         , row_number() over (partition by account_book_id, transaction_date, transaction_month, ta_id, company_name, credit_limit
                                 order by st asc, fid asc)   as r1
         , row_number() over (partition by account_book_id, transaction_date, transaction_month, ta_id, company_name, credit_limit
                                 order by st desc, fid desc) as r2
    from arst_f
)
   , arst_s as (
    select account_book_id
         , transaction_date
         , transaction_month
         , ta_id
         , company_name
         , credit_limit
         , sum(pay)                           as payment
         , sum(util)                          as utilized_amount
         , sum(su)                            as sales_update
         , max(if(r1 = 1, PRE_BALANCE, null)) as opening_balance
         , max(if(r2 = 1, CUR_BALANCE, null)) as closing_balance
    from arst_w
    group by account_book_id, transaction_date, transaction_month, ta_id, company_name, credit_limit
)
   , arst_dy as (
    select biz_date
    from parms.silver_job_sit_fct_acct_book_day_fin_system
    where has_sap = 'Y'
)
select to_date(a.transaction_date, 'yyyy-MM-dd') as transaction_date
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
     , 'PSFT'                                    as source_system 
     , a.account_book_id                                          
     
     
from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
           , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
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
           
           , max(a.account_book_id)                                           as account_book_id 
      from parms.silver_job_sit_fct_acct_book_flow_di a
      where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
        and a.status = 'A'
        and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
        
        
        and a.has_psft = 'Y' 
      group by substr(a.STATUS_TIME, 1, 10)
             , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
             , a.ta_id
             , a.company_name
             , a.credit_limit
             ) a
         left join
     (select transaction_date
           , transaction_month
           , ta_id
           , company_name
           , credit_limit
           , PRE_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
                 , a.ta_id
                 , a.company_name
                 , a.credit_limit
                 , a.PRE_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
                     ,a.ta_id
                     ,a.company_name
                     ,a.credit_limit
                     ORDER BY a.status_time asc
                         ,a.account_book_flow_id asc
                     ) RM
            from parms.silver_job_sit_fct_acct_book_flow_di a
            where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              
              
              and a.has_psft = 'Y') t 
      where rm = 1) b
     on a.transaction_date = b.transaction_date
         and a.transaction_month = b.transaction_month
         and coalesce(a.ta_id, -1) = coalesce(b.ta_id, -1)
         and coalesce(a.company_name, -1) = coalesce(b.company_name, -1)
         and coalesce(a.credit_limit, 0) = coalesce(b.credit_limit, 0)
         left join
     (select transaction_date
           , transaction_month
           , ta_id
           , company_name
           , credit_limit
           , CUR_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
                 , a.ta_id
                 , a.company_name
                 , a.credit_limit
                 , a.CUR_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
                     ,a.ta_id
                     ,a.company_name
                     ,a.credit_limit
                     ORDER BY a.status_time desc
                         ,a.account_book_flow_id desc
                     ) RM
            from parms.silver_job_sit_fct_acct_book_flow_di a
            where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              
              
              and a.has_psft = 'Y') t 
      where rm = 1) c
     on a.transaction_date = c.transaction_date
         and a.transaction_month = c.transaction_month
         and coalesce(a.ta_id, -1) = coalesce(c.ta_id, -1)
         and coalesce(a.company_name, -1) = coalesce(c.company_name, -1)
         and coalesce(a.credit_limit, 0) = coalesce(c.credit_limit, 0)


union all
select to_date(s.transaction_date, 'yyyy-MM-dd') as transaction_date
     , s.transaction_month
     , s.opening_balance
     , s.payment
     , s.utilized_amount
     , s.closing_balance
     , case when length(s.credit_limit) = 0 then null else s.credit_limit end
     , s.ta_id                                   as main_ta_id
     , getdate()                                 as create_time
     , getdate()                                 as update_time
     , s.company_name                            as customer_name
     , s.ta_id                                   as pams_customer_id
     , s.sales_update
     , 'SAP'                                     as source_system
     , s.account_book_id
     
from arst_s s
         join arst_dy dy
              on dy.biz_date = s.transaction_date;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta USING DELTA AS
with ewst_f as (
    select a.account_book_id
         , a.account_book_flow_id                                           as fid
         , a.STATUS_TIME                                                    as st
         , substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
         , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
         , a.ta_id
         , a.company_name
         , a.ewallet_fixed_threshold
         , a.PRE_BALANCE
         , a.CUR_BALANCE
         , case
               when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
                   then a.charge
               else 0
        end                                                                 as pay
         , case
               when a.TRAN_TYPE in ('REFUND', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED')
                   then a.charge
               when a.TRAN_TYPE in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
                   then a.charge * -1
               else 0
        end                                                                 as util
    from parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date a
    where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
      and a.status = 'A'
      and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
      and nvl(a.fin_system_rule, '#') <> 'FLIP' 
)
   , ewst_w as (
    select ewst_f.`account_book_id`, ewst_f.`fid`, ewst_f.`st`, ewst_f.`transaction_date`, ewst_f.`transaction_month`, ewst_f.`ta_id`, ewst_f.`company_name`, ewst_f.`ewallet_fixed_threshold`, ewst_f.`PRE_BALANCE`, ewst_f.`CUR_BALANCE`, ewst_f.`pay`, ewst_f.`util`
         , row_number() over (partition by account_book_id, transaction_date, transaction_month, ta_id, company_name, ewallet_fixed_threshold
                                 order by st asc, fid asc)   as r1
         , row_number() over (partition by account_book_id, transaction_date, transaction_month, ta_id, company_name, ewallet_fixed_threshold
                                 order by st desc, fid desc) as r2
    from ewst_f
)
   , ewst_s as (
    select account_book_id
         , transaction_date
         , transaction_month
         , ta_id
         , company_name
         , ewallet_fixed_threshold
         , sum(pay)                           as payment
         , sum(util)                          as utilized_amount
         , max(if(r1 = 1, PRE_BALANCE, null)) as opening_balance
         , max(if(r2 = 1, CUR_BALANCE, null)) as closing_balance
    from ewst_w
    group by account_book_id, transaction_date, transaction_month, ta_id, company_name, ewallet_fixed_threshold
)
   , ewst_dy as (
    select biz_date
    from parms.silver_job_sit_fct_acct_book_day_fin_system
    where has_sap = 'Y'
)
select NULLIF(a.transaction_date, '')
     , a.transaction_month
     , b.pre_balance                                                         as opening_balance
     , a.payment
     , a.utilized_amount
     , c.CUR_BALANCE                                                         as closing_balance
     , CASE WHEN a.ewallet_fixed_threshold = '' THEN '0' ELSE a.ewallet_fixed_threshold END as threshold
     , a.ta_id                                                               as main_ta_id
     , getdate()                                                             as create_time
     , getdate()                                                             as update_time
     , a.company_name                                                        as customer_name
     , a.ta_id                                                               as pams_customer_id
     , 'PSFT'                                                                as source_system 
     , a.account_book_id                                                                      
     
     
from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
           , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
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
           
           , max(a.account_book_id)                                           as account_book_id 
      from parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date a
      where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
        and a.status = 'A'
        and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
        
        
        and a.has_psft = 'Y' 
      group by substr(a.STATUS_TIME, 1, 10)
             , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
             , a.ta_id
             , a.company_name
             , a.ewallet_fixed_threshold
             ) a
         left join
     (select transaction_date
           , transaction_month
           , ta_id
           , company_name
           , ewallet_fixed_threshold
           , PRE_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
                 , a.ta_id
                 , a.company_name
                 , a.ewallet_fixed_threshold
                 , a.PRE_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
                     ,a.ta_id
                     ,a.company_name
                     ,a.ewallet_fixed_threshold
                     ORDER BY a.status_time asc
                         ,a.account_book_flow_id asc
                     ) RM
            from parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date a
            where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              
              
              and a.has_psft = 'Y') t 
      where rm = 1) b
     on a.transaction_date = b.transaction_date
         and a.transaction_month = b.transaction_month
         and coalesce(a.ta_id, -1) = coalesce(b.ta_id, -1)
         and coalesce(a.company_name, -1) = coalesce(b.company_name, -1)
         and coalesce(a.ewallet_fixed_threshold, 0) = coalesce(b.ewallet_fixed_threshold, 0)
         left join
     (select transaction_date
           , transaction_month
           , ta_id
           , company_name
           , ewallet_fixed_threshold
           , CUR_BALANCE
      from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
                 , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
                 , a.ta_id
                 , a.company_name
                 , a.ewallet_fixed_threshold
                 , a.CUR_BALANCE
                 , ROW_NUMBER()                                                        OVER(PARTITION BY substr(a.STATUS_TIME,1,10)
                     ,date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
                     ,a.ta_id
                     ,a.company_name
                     ,a.ewallet_fixed_threshold
                     ORDER BY a.status_time desc
                         ,a.account_book_flow_id desc
                     ) RM
            from parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date a
            where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              
              
              and a.has_psft = 'Y') t 
      where rm = 1) c
     on a.transaction_date = c.transaction_date
         and a.transaction_month = c.transaction_month
         and coalesce(a.ta_id, -1) = coalesce(c.ta_id, -1)
         and coalesce(a.company_name, -1) = coalesce(c.company_name, -1)
         and coalesce(a.ewallet_fixed_threshold, 0) = coalesce(c.ewallet_fixed_threshold, 0)


union all
select NULLIF(s.transaction_date, '')
     , s.transaction_month
     , s.opening_balance
     , s.payment
     , s.utilized_amount
     , s.closing_balance
     , CASE WHEN s.ewallet_fixed_threshold = '' THEN '0' ELSE s.ewallet_fixed_threshold END as threshold
     , s.ta_id                                                               as main_ta_id
     , getdate()                                                             as create_time
     , getdate()                                                             as update_time
     , s.company_name                                                        as customer_name
     , s.ta_id                                                               as pams_customer_id
     , 'SAP'                                                                 as source_system
     , s.account_book_id
     
from ewst_s s
         join ewst_dy dy
              on dy.biz_date = s.transaction_date;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ar_account_balance_detail_ta USING DELTA AS
with ard_ta as (
select NULLIF(substr(a.STATUS_TIME, 1, 10), '')                         as transaction_date
     , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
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
     
     , case
           when a.TRAN_TYPE = 'REFRESH'
               then a.cur_balance - a.pre_balance
           else 0
    end                                                                 as Sales_Update
     , a.account_book_flow_id
     , g.relation_No
     , concat(f.gst_rate, '%')                                             gst_rate
     
     , a.tran_type                                                      as src_tran_type
     , a.has_psft
     , a.has_sap
     , a.sap_commission_invoice_no
from parms.silver_job_sit_fct_acct_book_flow_di a
         left join
     (select distinct filename, relation_no
      from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge) g
     on a.filename = g.filename
         left join (select order_No, max(gst_rate) gst_rate
                    from parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
                    group by order_No) f
                   on a.order_No = f.order_NO


where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
  and a.status = 'A'
  and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
  and (a.tran_type not in
       ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
    or (a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                        'COMMISSION_KICK_BACK_REVERSAL') and a.commission_flag = 'Y')
    ) )
select transaction_date
     , transaction_month
     , transaction_type
     , invoice_date
     , invoice_number
     , pams_order_no
     , invoice_amount_exc_gst
     , invoice_gst_amount
     , invoice_amount_inc_gst
     , ta_reference_no
     , main_ta_id
     , create_time
     , update_time
     , commission_amount_exc_gst
     , commission_gst_amount
     , commission_amount_inc_gst
     , opening_balance
     , payment
     , closing_balance
     , threshold
     , credit_limit
     , customer_name
     , pams_customer_id
     , Sales_Update
     , account_book_flow_id
     , relation_No
     , gst_rate
     , 'PSFT'                                                           as source_system 
     
from ard_ta
where has_psft = 'Y'

union all
select distinct transaction_date
     , transaction_month
     , transaction_type
     , invoice_date
     
     , case
           when src_tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
               then sap_commission_invoice_no
           else invoice_number
    end                                                                 as invoice_number
     , pams_order_no
     , invoice_amount_exc_gst
     , invoice_gst_amount
     , invoice_amount_inc_gst
     , ta_reference_no
     , main_ta_id
     , create_time
     , update_time
     , commission_amount_exc_gst
     , commission_gst_amount
     , commission_amount_inc_gst
     , opening_balance
     , payment
     , closing_balance
     , threshold
     , credit_limit
     , customer_name
     , pams_customer_id
     , Sales_Update
     , account_book_flow_id
     , cast(null as string)                                             as relation_no 
     , gst_rate
     , 'SAP'                                                            as source_system
     
from ard_ta
where has_sap = 'Y';

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta USING DELTA AS
with ewd_ta as (
select NULLIF(f1.trans_time, '')                                             as order_date_special_define 
     , NULLIF(substr(a.STATUS_TIME, 1, 10), '')                              as transaction_date
     , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')      as transaction_month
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
     
     , a.CUR_BALANCE                                                         as closing_balance
     , decode(a.ewallet_fixed_threshold, '', '0', a.ewallet_fixed_threshold) as threshold
     , a.PRE_BALANCE                                                         as opening_balance
     , a.company_name                                                        as customer_name
     , a.ta_id                                                               as pams_customer_id
     , a.account_book_flow_id
     , case
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.admin_fee_invoice_no is not null
               and a.invoice_no is not null 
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
     
     , g.relation_no
     , concat(f.gst_rate, '%')                                                  gst_rate
     
     , a.tran_type                                                           as src_tran_type
     , a.has_psft
     , a.has_sap
     , a.sap_commission_invoice_no
     , a.sap_fliptopup_invoice_no
from parms.silver_job_sit_fct_acct_book_flow_di a
         left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
                    ) f1
                   on a.order_No = f1.order_No
         left join
     (select distinct filename, relation_no
      from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a) g
     on a.filename = g.filename
         left join (select order_No, max(gst_rate) gst_rate
                    from parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
                    group by order_No) f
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
    ) )
select order_date_special_define
     , transaction_date
     , transaction_month
     , transaction_type
     , invoice_date
     , invoice_number
     , pams_order_no
     , GALAXY_ORDER_NO
     , invoice_amount_exc_gst
     , invoice_gst_amount
     , invoice_amount_inc_gst
     , ta_reference_no
     , main_ta_id
     , create_time
     , update_time
     , commission_amount_exc_gst
     , commission_gst_amount
     , commission_amount_inc_gst
     , closing_balance
     , threshold
     , opening_balance
     , customer_name
     , pams_customer_id
     , account_book_flow_id
     , tax_invoice_or_credit_note_no
     , Admin_Fee
     , Admin_Fee_before_GST
     , Admin_Fee_GST_Amount
     , relation_no
     , gst_rate
     , 'PSFT'                                                                as source_system        
     , cast(null as string)                                                  as fliptopup_invoice_no 
     
from ewd_ta
where has_psft = 'Y'

union all
select distinct order_date_special_define
     , transaction_date      
     , transaction_month
     , transaction_type
     , invoice_date          
     
     , case
           when src_tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
               then sap_commission_invoice_no
           else invoice_number
    end                                                                      as invoice_number
     , pams_order_no
     , GALAXY_ORDER_NO
     , invoice_amount_exc_gst
     , invoice_gst_amount
     , invoice_amount_inc_gst
     , ta_reference_no
     , main_ta_id
     , create_time
     , update_time
     , commission_amount_exc_gst
     , commission_gst_amount
     , commission_amount_inc_gst
     , closing_balance
     , threshold
     , opening_balance
     , customer_name
     , pams_customer_id
     , account_book_flow_id
     , tax_invoice_or_credit_note_no 
     , Admin_Fee
     , Admin_Fee_before_GST
     , Admin_Fee_GST_Amount
     , cast(null as string)                                                  as relation_no 
     , gst_rate
     , 'SAP'                                                                 as source_system
     
     , case
           when src_tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
               then sap_fliptopup_invoice_no
    end                                                                      as fliptopup_invoice_no
     
from ewd_ta
where has_sap = 'Y'
  and src_tran_type not in ('FLIPTOPUP_KICK_BACK', 'FLIPTOPUP_RETURN');

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_tax_invoice_ta USING DELTA AS
with ti_ta as (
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
     
     , a.GST_AMOUNT                                                     as invoice_gst_amount
     
     , a.CHARGE                                                         as invoice_amount_inc_gst
     , NULLIF(case
                  when a.TRAN_TYPE = 'ONLINE_TOPUP'
                      then a.create_time
                  when a.TRAN_TYPE = 'ONLINE_E_WALLET_WITHDRAWAL'
                       and NULLIF(a.SOURCE_TRANSACTION_TIME, '') is null
                      then a.CREATE_TIME
                  else a.SOURCE_TRANSACTION_TIME
                  end, '') as payment_date
     , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as payment_month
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
     
     
     , 'MAIN'                                                           as seg
     , a.TRAN_TYPE                                                      as src_tran_type
     , a.ACCOUNT_BOOK_TYPE                                              as src_account_book_type
     , a.create_time                                                    as src_create_time
     , a.has_psft
     , a.has_sap
     , a.sap_ar_account_id
     , a.sap_ewallet_id
from parms.silver_job_sit_fct_acct_book_flow_di a
         left outer join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
      group by order_No) b
     ON case
                 when a.tran_type in
                      ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL', 'OFFLINE_TOPUP', 'ONLINE_TOPUP')
                     then a.invoice_no
                 else a.order_No end = b.order_No
where a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP', 'OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
  and a.CHARGE <> 0
  and a.BEF_GST_AMOUNT <> 0
  and a.status = 'A' union all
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
     
     , a.Admin_Fee_GST_Amount                                           as invoice_gst_amount
     
     , a.Admin_Fee                                                      as invoice_amount_inc_gst
     , NULLIF(case
                  when a.TRAN_TYPE = 'ONLINE_TOPUP'
                      then a.create_time
                  when a.TRAN_TYPE = 'ONLINE_E_WALLET_WITHDRAWAL'
                       and NULLIF(a.SOURCE_TRANSACTION_TIME, '') is null
                      then a.CREATE_TIME
                  else a.SOURCE_TRANSACTION_TIME
                  end, '') as payment_date
     , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as payment_month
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
     
     
     , 'ADMIN_FEE'                                                      as seg
     , a.TRAN_TYPE                                                      as src_tran_type
     , a.ACCOUNT_BOOK_TYPE                                              as src_account_book_type
     , a.create_time                                                    as src_create_time
     , a.has_psft
     , a.has_sap
     , a.sap_ar_account_id
     , a.sap_ewallet_id
from parms.silver_job_sit_fct_acct_book_flow_di a
         left outer join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
      group by order_No) b
     ON case
                 when a.tran_type in
                      ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL', 'OFFLINE_TOPUP', 'ONLINE_TOPUP')
                     then a.invoice_no
                 else a.order_No end = b.order_No
where a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
  and a.CHARGE <> 0
  and a.admin_fee is not null 
  and a.BEF_GST_AMOUNT <> 0
  and a.status = 'A' )
select invoice_date
     , invoice_number
     , invoice_amount_exc_gst
     , invoice_gst_amount
     , invoice_amount_inc_gst
     , payment_date
     , payment_month
     , payment_type
     , payment_id
     , payment_reference_id
     , main_ta_id
     , create_time
     , update_time
     , type
     , customer_name
     , pams_customer_id
     , item_description
     , gst_rate                                                         as gst_code 
     , incentive_amount_exc_gst
     , incentive_gst_amount
     , incentive_amount_inc_gst
     , account_book_flow_id
     , 'PSFT'                                                           as source_system        
     , cast(null as string)                                             as fliptopup_invoice_no 
     
from ti_ta
where has_psft = 'Y'



union all
select distinct invoice_date
     , invoice_number
     , invoice_amount_exc_gst
     , invoice_gst_amount
     , invoice_amount_inc_gst
     , payment_date
     , payment_month
     , payment_type
     , payment_id
     , payment_reference_id
     , main_ta_id
     , create_time
     , update_time
     , type
     , customer_name
     , pams_customer_id
     , case
           when src_tran_type in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then
               concat(concat(concat(concat(case
                   when src_account_book_type = 'AR_CREDIT'
                       then sap_ar_account_id
                   when src_account_book_type = 'E_WALLET'
                       then sap_ewallet_id
                   else ''
                   end, ' - Top up prepayment for '), CASE WHEN substr(src_create_time, 6, 2) = '01' THEN 'Jan' WHEN substr(src_create_time, 6, 2) = '02' THEN 'Feb' WHEN substr(src_create_time, 6, 2) = '03' THEN 'Mar' WHEN substr(src_create_time, 6, 2) = '04' THEN 'Apr' WHEN substr(src_create_time, 6, 2) = '05' THEN 'May' WHEN substr(src_create_time, 6, 2) = '06' THEN 'Jun' WHEN substr(src_create_time, 6, 2) = '07' THEN 'Jul' WHEN substr(src_create_time, 6, 2) = '08' THEN 'Aug' WHEN substr(src_create_time, 6, 2) = '09' THEN 'Sep' WHEN substr(src_create_time, 6, 2) = '10' THEN 'Oct' WHEN substr(src_create_time, 6, 2) = '11' THEN 'Nov' WHEN substr(src_create_time, 6, 2) = '12' THEN 'Dec' ELSE NULL END), ' '), substr(src_create_time, 1, 4))
           when src_tran_type in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               then concat(concat(concat(concat(sap_ewallet_id, case when seg = 'MAIN' then ' - Withdrawal for ' else ' - Withdrawal admin fee for ' end), CASE WHEN substr(src_create_time, 6, 2) = '01' THEN 'Jan' WHEN substr(src_create_time, 6, 2) = '02' THEN 'Feb' WHEN substr(src_create_time, 6, 2) = '03' THEN 'Mar' WHEN substr(src_create_time, 6, 2) = '04' THEN 'Apr' WHEN substr(src_create_time, 6, 2) = '05' THEN 'May' WHEN substr(src_create_time, 6, 2) = '06' THEN 'Jun' WHEN substr(src_create_time, 6, 2) = '07' THEN 'Jul' WHEN substr(src_create_time, 6, 2) = '08' THEN 'Aug' WHEN substr(src_create_time, 6, 2) = '09' THEN 'Sep' WHEN substr(src_create_time, 6, 2) = '10' THEN 'Oct' WHEN substr(src_create_time, 6, 2) = '11' THEN 'Nov' WHEN substr(src_create_time, 6, 2) = '12' THEN 'Dec' ELSE NULL END), ' '), substr(src_create_time, 1, 4))
           else item_description
    end                                                                 as item_description 
     , gst_rate                                                         as gst_code
     , incentive_amount_exc_gst
     , incentive_gst_amount
     , incentive_amount_inc_gst
     , account_book_flow_id
     , 'SAP'                                                            as source_system
     , cast(null as string)                                             as fliptopup_invoice_no 
     
from ti_ta
where has_sap = 'Y'






union all
select distinct NULLIF(coalesce(bci.invoice_date, a.CREATE_TIME), '')                  as invoice_date
     , cast(null as string)                                             as invoice_number
     , if(a.TRAN_TYPE = 'FLIPTOPUP_RETURN', -1, 1) * abs(a.BEF_GST_AMOUNT) as invoice_amount_exc_gst
     , if(a.TRAN_TYPE = 'FLIPTOPUP_RETURN', -1, 1) * abs(a.GST_AMOUNT)     as invoice_gst_amount
     , if(a.TRAN_TYPE = 'FLIPTOPUP_RETURN', -1, 1) * abs(a.CHARGE)         as invoice_amount_inc_gst
     , NULLIF(a.CREATE_TIME, '')                                        as payment_date
     , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as payment_month
     , 'Commission'                                                     as payment_type
     , a.TRANSACTION_ID                                                 as payment_id
     , fs.reference_no                                                  as payment_reference_id
     , a.ta_id                                                          as main_ta_id
     , getdate()                                                        as create_time
     , getdate()                                                        as update_time
     , a.tran_type                                                      as type
     , a.company_name                                                   as customer_name
     , a.ta_id                                                          as pams_customer_id
     , concat(concat(concat(concat(a.sap_ewallet_id, case
           when a.TRAN_TYPE = 'FLIPTOPUP_KICK_BACK'
               then ' - Top up prepayment (commission) for '
           else ' - Top up prepayment reversal (commission refund) for '
           end), CASE WHEN substr(a.CREATE_TIME, 6, 2) = '01' THEN 'Jan' WHEN substr(a.CREATE_TIME, 6, 2) = '02' THEN 'Feb' WHEN substr(a.CREATE_TIME, 6, 2) = '03' THEN 'Mar' WHEN substr(a.CREATE_TIME, 6, 2) = '04' THEN 'Apr' WHEN substr(a.CREATE_TIME, 6, 2) = '05' THEN 'May' WHEN substr(a.CREATE_TIME, 6, 2) = '06' THEN 'Jun' WHEN substr(a.CREATE_TIME, 6, 2) = '07' THEN 'Jul' WHEN substr(a.CREATE_TIME, 6, 2) = '08' THEN 'Aug' WHEN substr(a.CREATE_TIME, 6, 2) = '09' THEN 'Sep' WHEN substr(a.CREATE_TIME, 6, 2) = '10' THEN 'Oct' WHEN substr(a.CREATE_TIME, 6, 2) = '11' THEN 'Nov' WHEN substr(a.CREATE_TIME, 6, 2) = '12' THEN 'Dec' ELSE NULL END), ' '), substr(a.CREATE_TIME, 1, 4))                                      as item_description
     , concat(cast(round(cast(g.gst_rate as double)) as int), '%')            as gst_code 
     , null                                                             as incentive_amount_exc_gst
     , null                                                             as incentive_gst_amount
     , null                                                             as incentive_amount_inc_gst
     , a.account_book_flow_id
     , 'SAP'                                                            as source_system
     , a.sap_fliptopup_invoice_no                                       as fliptopup_invoice_no
     
from parms.silver_job_sit_fct_acct_book_flow_di a
         join parms.silver_job_sit_fct_acct_book_flow_fin_system fs
              on fs.account_book_flow_id = a.account_book_flow_id left join (select order_No, max(gst_rate) gst_rate
                    from parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
                    group by order_No) g
                   on g.order_No = fs.reference_no
         left join (select fliptopup_invoice_no, min(NULLIF(TRIM(invoice_date), '')) invoice_date 
                    from parms.bronze_raw_agent_agent_buyer_created_tax_invoice
                    where source_system = 'SAP'          
                      and status = 'complete'
                      and coalesce(type, 'normal') = 'normal'
                      and NULLIF(TRIM(fliptopup_invoice_no), '') is not null
                    group by fliptopup_invoice_no) bci
                   on bci.fliptopup_invoice_no = a.sap_fliptopup_invoice_no
where a.TRAN_TYPE in ('FLIPTOPUP_KICK_BACK', 'FLIPTOPUP_RETURN')
  and a.ACCOUNT_BOOK_TYPE = 'E_WALLET' 
  and a.has_sap = 'Y'
  and a.status = 'A'
  and a.CHARGE <> 0;

INSERT INTO parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta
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
       'PSFT' source_system,      
       null fliptopup_invoice_no;

INSERT INTO parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta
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
       'PSFT' source_system,      
       null fliptopup_invoice_no;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix USING DELTA AS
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
       'PSFT' source_system,      
       null fliptopup_invoice_no;

INSERT INTO parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix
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
       'PSFT' source_system,      
       null fliptopup_invoice_no;

INSERT INTO parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix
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
       'PSFT' source_system,      
       null fliptopup_invoice_no;

INSERT INTO parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix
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
       'PSFT' source_system,      
       null fliptopup_invoice_no;

INSERT INTO parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix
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
       'PSFT' source_system,      
       null fliptopup_invoice_no;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta USING DELTA AS
select `order_date_special_define`, `transaction_date`, `transaction_month`, `transaction_type`, `invoice_date`, `invoice_number`, `pams_order_no`, `galaxy_order_no`, `invoice_amount_exc_gst`, `invoice_gst_amount`, `invoice_amount_inc_gst`, `ta_reference_no`, `main_ta_id`, `create_time`, `update_time`, `commission_amount_exc_gst`, `commission_gst_amount`, `commission_amount_inc_gst`, `closing_balance`, `threshold`, `opening_balance`, `customer_name`, `pams_customer_id`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `fliptopup_invoice_no` from parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta
where (pams_order_No not in ('BME211209002678', 'BME211213001530', 'BME211213000261')
    or pams_order_No is null
    or coalesce(source_system, 'PSFT') <> 'PSFT') union all
select `order_date_special_define`, `transaction_date`, `transaction_month`, `transaction_type`, `invoice_date`, `invoice_number`, `pams_order_no`, `galaxy_order_no`, `invoice_amount_exc_gst`, `invoice_gst_amount`, `invoice_amount_inc_gst`, `ta_reference_no`, `main_ta_id`, `create_time`, `update_time`, `commission_amount_exc_gst`, `commission_gst_amount`, `commission_amount_inc_gst`, `closing_balance`, `threshold`, `opening_balance`, `customer_name`, `pams_customer_id`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `fliptopup_invoice_no` from parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta
where pams_order_No in ('BME211209002678', 'BME211213001530', 'BME211213000261')
  and transaction_type not in ('Fixed Commission Payout', 'Fixed Commission Return')
  and coalesce(source_system, 'PSFT') = 'PSFT' union all
select `order_date_special_define`, `transaction_date`, `transaction_month`, `transaction_type`, `invoice_date`, `invoice_number`, `pams_order_no`, `galaxy_order_no`, `invoice_amount_exc_gst`, `invoice_gst_amount`, `invoice_amount_inc_gst`, `ta_reference_no`, `main_ta_id`, `create_time`, `update_time`, `commission_amount_exc_gst`, `commission_gst_amount`, `commission_amount_inc_gst`, `closing_balance`, `threshold`, `opening_balance`, `customer_name`, `pams_customer_id`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `fliptopup_invoice_no` from parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix
;
