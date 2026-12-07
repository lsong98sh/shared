-- ---------------------------------------------------------------------------
-- key      : S809
-- job      : pams_reports_balance_report_3.3.1
-- layer    : gold
-- variant  : new
-- target(s): parms.gold_report_bmereport_report_ta_ar_account_balance_summary, parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary, parms.gold_report_bmereport_report_ta_ar_account_balance_detail, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail
-- baseline : dataworks-new/_parse/code/pams_reports_balance_report_3.3.1.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'cte_insert': 4, 'trunc': 0, 'star': 2, 'datefunc': 34, 'pipes': 0, 'decode': 2, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 68}
-- ---------------------------------------------------------------------------
-- 列名对齐 : gold_report_bmereport_report_ta_ar_account_balance_summary: 列数不匹配 n=22 契约=20(期望 19)，跳过; gold_report_bmereport_report_ta_ewallet_account_balance_summary: 列数不匹配 n=20 契约=18(期望 17)，跳过; gold_report_bmereport_report_ta_ar_account_balance_detail: 列数不匹配 n=34 契约=33(期望 32)，跳过; gold_report_bmereport_report_ta_ewallet_account_balance_detail: 列数不匹配 n=40 契约=37(期望 36)，跳过
CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ar_account_balance_summary USING DELTA AS
with ars_f as (
    select a.account_book_id
         , a.account_book_flow_id                                           as fid
         , a.STATUS_TIME                                                    as st
         , substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
         , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
         , a.company_name
         , a.customer_group
         , a.DICT_NAME_CustomerGroup
         , a.category
         , a.DICT_NAME_Category
         , a.ta_id
         , a.ar_fixed_threshold
         , a.credit_limit
         , a.sap_ar_account_id                                              as sap_id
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
   , ars_w as (
    select ars_f.`account_book_id`, ars_f.`fid`, ars_f.`st`, ars_f.`transaction_date`, ars_f.`transaction_month`, ars_f.`company_name`, ars_f.`customer_group`, ars_f.`DICT_NAME_CustomerGroup`, ars_f.`category`, ars_f.`DICT_NAME_Category`, ars_f.`ta_id`, ars_f.`ar_fixed_threshold`, ars_f.`credit_limit`, ars_f.`sap_id`, ars_f.`PRE_BALANCE`, ars_f.`CUR_BALANCE`, ars_f.`pay`, ars_f.`util`, ars_f.`su`
         , row_number() over (partition by account_book_id, transaction_date, transaction_month, company_name, customer_group
                                 , DICT_NAME_CustomerGroup, category, DICT_NAME_Category, ta_id, ar_fixed_threshold, credit_limit
                                 order by st asc, fid asc)                                      as r1
         , row_number() over (partition by account_book_id, transaction_date, transaction_month, company_name, customer_group
                                 , DICT_NAME_CustomerGroup, category, DICT_NAME_Category, ta_id, ar_fixed_threshold, credit_limit
                                 order by st desc, fid desc)                                    as r2
         , row_number() over (partition by account_book_id, transaction_date, transaction_month, company_name, customer_group
                                 , DICT_NAME_CustomerGroup, category, DICT_NAME_Category, ta_id, ar_fixed_threshold, credit_limit
                                 order by if(sap_id is null, 1, 0) asc, st desc, fid desc)      as r3
    from ars_f
)
   , ars_s as (
    select account_book_id
         , transaction_date
         , transaction_month
         , company_name
         , customer_group
         , DICT_NAME_CustomerGroup
         , category
         , DICT_NAME_Category
         , ta_id
         , ar_fixed_threshold
         , credit_limit
         , sum(pay)                              as payment
         , sum(util)                             as utilized_amount
         , sum(su)                               as sales_update
         , max(if(r1 = 1, PRE_BALANCE, null))    as opening_balance
         , max(if(r2 = 1, CUR_BALANCE, null))    as closing_balance
         , max(if(r3 = 1, sap_id, null))         as flow_sap_id
    from ars_w
    group by account_book_id, transaction_date, transaction_month, company_name, customer_group
           , DICT_NAME_CustomerGroup, category, DICT_NAME_Category, ta_id, ar_fixed_threshold, credit_limit
)
   , ars_dy as (
    select biz_date
    from parms.silver_job_sit_fct_acct_book_day_fin_system
    where has_sap = 'Y'
)
   , ars_bk as (
    select account_book_id
         , account_id
         , NULLIF(TRIM(sap_source_account_book_id), '') as sap_book_id
    from parms.bronze_raw_agent_account_book
    )
select to_date(a.transaction_date, 'yyyy-MM-dd') as transaction_date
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
     , 'PSFT'                                    as source_system   
     , cast(null as string)                      as sap_customer_id 
     , a.account_book_id                                            
     
     
from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
           , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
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
           , max(a.account_book_id)                                           as account_book_id 
      from parms.silver_job_sit_fct_acct_book_flow_di a
      where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
        and a.status = 'A'
        and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
        
        
        and a.has_psft = 'Y' 
      group by substr(a.STATUS_TIME, 1, 10)
             , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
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
                 , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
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
                     ,date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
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
            from parms.silver_job_sit_fct_acct_book_flow_di a
            where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              
              
              and a.has_psft = 'Y') t 
      where rm = 1) b
     on a.transaction_date = b.transaction_date
         and a.transaction_month = b.transaction_month
         and coalesce(a.company_name, -1) = coalesce(b.company_name, -1)
         and coalesce(a.customer_group, -1) = coalesce(b.customer_group, -1)
         and coalesce(a.DICT_NAME_CustomerGroup, -1) = coalesce(b.DICT_NAME_CustomerGroup, -1)
         and coalesce(a.category, -1) = coalesce(b.category, -1)
         and coalesce(a.DICT_NAME_Category, -1) = coalesce(b.DICT_NAME_Category, -1)
         and coalesce(a.peoplesoft_ar_account_id, 0) = coalesce(b.peoplesoft_ar_account_id, 0)
         and coalesce(a.ta_id, -1) = coalesce(b.ta_id, -1)
         and coalesce(a.ar_fixed_threshold, 0) = coalesce(b.ar_fixed_threshold, 0)
         and coalesce(a.credit_limit, 0) = coalesce(b.credit_limit, 0)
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
                 , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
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
                     ,date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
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
            from parms.silver_job_sit_fct_acct_book_flow_di a
            where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              
              
              and a.has_psft = 'Y') t 
      where rm = 1) c
     on a.transaction_date = c.transaction_date
         and a.transaction_month = c.transaction_month
         and coalesce(a.company_name, -1) = coalesce(c.company_name, -1)
         and coalesce(a.customer_group, -1) = coalesce(c.customer_group, -1)
         and coalesce(a.DICT_NAME_CustomerGroup, -1) = coalesce(c.DICT_NAME_CustomerGroup, -1)
         and coalesce(a.category, -1) = coalesce(c.category, -1)
         and coalesce(a.DICT_NAME_Category, -1) = coalesce(c.DICT_NAME_Category, -1)
         and coalesce(a.peoplesoft_ar_account_id, 0) = coalesce(c.peoplesoft_ar_account_id, 0)
         and coalesce(a.ta_id, -1) = coalesce(c.ta_id, -1)
         and coalesce(a.ar_fixed_threshold, 0) = coalesce(c.ar_fixed_threshold, 0)
         and coalesce(a.credit_limit, 0) = coalesce(c.credit_limit, 0)

union all
select to_date(s.transaction_date, 'yyyy-MM-dd')  as transaction_date
     , s.transaction_month
     , s.company_name
     , s.customer_group
     , s.DICT_NAME_CustomerGroup
     , s.category
     , s.DICT_NAME_Category
     , cast(null as string)                      as peoplesoft_ar_account_id 
     , s.ta_id                                   as pams_customer_id
     , s.opening_balance
     , s.payment
     , s.utilized_amount
     , s.closing_balance
     , case
           when length(s.ar_fixed_threshold) = 0
               then null
           else s.ar_fixed_threshold end            ar_fixed_threshold
     , case
           when length(s.credit_limit) = 0
               then null
           else s.credit_limit end                  credit_limit
     , s.ta_id                                   as main_ta_id
     , getdate()                                 as create_time
     , getdate()                                 as update_time
     , s.sales_update
     , 'SAP'                                     as source_system
     
     , coalesce(s.flow_sap_id, bk.sap_book_id, concat('PENDING_SAP_AR_', cast(bk.account_id as string))) as sap_customer_id 
     , s.account_book_id
     
from ars_s s
         join ars_dy dy
              on dy.biz_date = s.transaction_date
         left join ars_bk bk
                   on bk.account_book_id = s.account_book_id;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary USING DELTA AS
with ews_f as (
    select a.account_book_id
         , a.account_book_flow_id                                           as fid
         , a.STATUS_TIME                                                    as st
         , substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
         , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
         , a.company_name
         , a.customer_group
         , a.DICT_NAME_CustomerGroup
         , a.category
         , a.DICT_NAME_Category
         , a.ta_id
         , a.ewallet_fixed_threshold
         , a.sap_ewallet_id                                                 as sap_id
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
               
               when a.TRAN_TYPE in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL',
                                    'OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
                   then a.charge * -1
               else 0
        end                                                                 as util
    from parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date a
    where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
      and a.status = 'A'
      and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
      and nvl(a.fin_system_rule, '#') <> 'FLIP' 
)
   , ews_w as (
    select ews_f.`account_book_id`, ews_f.`fid`, ews_f.`st`, ews_f.`transaction_date`, ews_f.`transaction_month`, ews_f.`company_name`, ews_f.`customer_group`, ews_f.`DICT_NAME_CustomerGroup`, ews_f.`category`, ews_f.`DICT_NAME_Category`, ews_f.`ta_id`, ews_f.`ewallet_fixed_threshold`, ews_f.`sap_id`, ews_f.`PRE_BALANCE`, ews_f.`CUR_BALANCE`, ews_f.`pay`, ews_f.`util`
         , row_number() over (partition by account_book_id, transaction_date, transaction_month, company_name, customer_group
                                 , DICT_NAME_CustomerGroup, category, DICT_NAME_Category, ta_id, ewallet_fixed_threshold
                                 order by st asc, fid asc)                                      as r1
         , row_number() over (partition by account_book_id, transaction_date, transaction_month, company_name, customer_group
                                 , DICT_NAME_CustomerGroup, category, DICT_NAME_Category, ta_id, ewallet_fixed_threshold
                                 order by st desc, fid desc)                                    as r2
         , row_number() over (partition by account_book_id, transaction_date, transaction_month, company_name, customer_group
                                 , DICT_NAME_CustomerGroup, category, DICT_NAME_Category, ta_id, ewallet_fixed_threshold
                                 order by if(sap_id is null, 1, 0) asc, st desc, fid desc)      as r3
    from ews_f
)
   , ews_s as (
    select account_book_id
         , transaction_date
         , transaction_month
         , company_name
         , customer_group
         , DICT_NAME_CustomerGroup
         , category
         , DICT_NAME_Category
         , ta_id
         , ewallet_fixed_threshold
         , sum(pay)                              as payment
         , sum(util)                             as utilized_amount
         , max(if(r1 = 1, PRE_BALANCE, null))    as opening_balance
         , max(if(r2 = 1, CUR_BALANCE, null))    as closing_balance
         , max(if(r3 = 1, sap_id, null))         as flow_sap_id
    from ews_w
    group by account_book_id, transaction_date, transaction_month, company_name, customer_group
           , DICT_NAME_CustomerGroup, category, DICT_NAME_Category, ta_id, ewallet_fixed_threshold
)
   , ews_dy as (
    select biz_date
    from parms.silver_job_sit_fct_acct_book_day_fin_system
    where has_sap = 'Y'
)
   , ews_bk as (
    select account_book_id
         , account_id
         , NULLIF(TRIM(sap_source_account_book_id), '') as sap_book_id
    from parms.bronze_raw_agent_account_book
    )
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
     
     , CASE WHEN a.ewallet_fixed_threshold = '' THEN '0' ELSE a.ewallet_fixed_threshold END as threshold
     , a.ta_id                                                               as main_ta_id
     , getdate()                                                             as create_time
     , getdate()                                                             as update_time
     , 'PSFT'                                                                as source_system   
     , cast(null as string)                                                  as sap_customer_id 
     , a.account_book_id                                                                        
     
     
from (select substr(a.STATUS_TIME, 1, 10)                                     as transaction_date
           , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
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
                
                when a.TRAN_TYPE in ('BOOKING_ORDER', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL',
                                     'OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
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
                 , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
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
                     ,date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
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
            from parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date a
            where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              
              
              and a.has_psft = 'Y') t 
      where rm = 1) b
     on a.transaction_date = b.transaction_date
         and a.transaction_month = b.transaction_month
         and coalesce(a.company_name, -1) = coalesce(b.company_name, -1)
         and coalesce(a.customer_group, -1) = coalesce(b.customer_group, -1)
         and coalesce(a.DICT_NAME_CustomerGroup, -1) = coalesce(b.DICT_NAME_CustomerGroup, -1)
         and coalesce(a.category, -1) = coalesce(b.category, -1)
         and coalesce(a.DICT_NAME_Category, -1) = coalesce(b.DICT_NAME_Category, -1)
         and coalesce(a.peoplesoft_ewallet_id, 0) = coalesce(b.peoplesoft_ewallet_id, 0)
         and coalesce(a.ta_id, -1) = coalesce(b.ta_id, -1)
         and coalesce(a.ewallet_fixed_threshold, 0) = coalesce(b.ewallet_fixed_threshold, 0)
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
                 , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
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
                     ,date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')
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
            from parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date a
            where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
              and a.status = 'A'
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed'))
              
              
              and a.has_psft = 'Y') t 
      where rm = 1) c
     on a.transaction_date = c.transaction_date
         and a.transaction_month = c.transaction_month
         and coalesce(a.company_name, -1) = coalesce(c.company_name, -1)
         and coalesce(a.customer_group, -1) = coalesce(c.customer_group, -1)
         and coalesce(a.DICT_NAME_CustomerGroup, -1) = coalesce(c.DICT_NAME_CustomerGroup, -1)
         and coalesce(a.category, -1) = coalesce(c.category, -1)
         and coalesce(a.DICT_NAME_Category, -1) = coalesce(c.DICT_NAME_Category, -1)
         and coalesce(a.peoplesoft_ewallet_id, 0) = coalesce(c.peoplesoft_ewallet_id, 0)
         and coalesce(a.ta_id, -1) = coalesce(c.ta_id, -1)
         and coalesce(a.ewallet_fixed_threshold, 0) = coalesce(c.ewallet_fixed_threshold, 0)

union all
select NULLIF(s.transaction_date, '')
     , s.transaction_month
     , s.company_name
     , s.customer_group
     , s.DICT_NAME_CustomerGroup
     , s.category
     , s.DICT_NAME_Category
     , cast(null as string)                                                  as people_soft_customer_id 
     , s.ta_id                                                               as pams_customer_id
     , s.opening_balance
     , s.payment
     , s.utilized_amount
     , s.closing_balance
     , CASE WHEN s.ewallet_fixed_threshold = '' THEN '0' ELSE s.ewallet_fixed_threshold END as threshold
     , s.ta_id                                                               as main_ta_id
     , getdate()                                                             as create_time
     , getdate()                                                             as update_time
     , 'SAP'                                                                 as source_system
     
     , coalesce(s.flow_sap_id, bk.sap_book_id, concat('PENDING_SAP_EW_', cast(bk.account_id as string))) as sap_customer_id 
     , s.account_book_id
     
from ews_s s
         join ews_dy dy
              on dy.biz_date = s.transaction_date
         left join ews_bk bk
                   on bk.account_book_id = s.account_book_id;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ar_account_balance_detail USING DELTA AS
with ard as (
select NULLIF(substr(a.STATUS_TIME, 1, 10), '')                         as    transaction_date
     , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as    transaction_month
     , a.category                                                       as    category_type           
     , a.DICT_NAME_Category                                             as    category_name           
     , a.company_name                                                   as    customer_name           
     , a.customer_group                                                 as    customer_group          
     , a.DICT_NAME_CustomerGroup                                        as    customer_group_name     
     , a.peoplesoft_ar_account_id                                       as    people_soft_customer_id 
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
     
     , g.relation_no                                                    as    raltion_no              
     , concat(f.gst_rate, '%')                                                gst_rate
     
     , a.has_psft                                                                                     
     , a.has_sap                                                                                      
     , a.sap_ar_account_id                                                                            
     , a.sap_commission_invoice_no                                                                    
     , a.tran_type                                                      as    src_tran_type           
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
     , category_type
     , category_name
     , customer_name
     , customer_group
     , customer_group_name
     , people_soft_customer_id
     , pams_customer_id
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
     , Sales_Update
     , account_book_flow_id
     , raltion_no
     , gst_rate
     , 'PSFT'               as source_system   
     , cast(null as string) as sap_customer_id 
     
     
from ard
where has_psft = 'Y'

union all
select distinct transaction_date
     , transaction_month
     , category_type
     , category_name
     , customer_name
     , customer_group
     , customer_group_name
     , cast(null as string) as people_soft_customer_id 
     , pams_customer_id
     , transaction_type
     , invoice_date
     
     , case
           when src_tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
               then sap_commission_invoice_no
           else invoice_number
    end                     as invoice_number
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
     , Sales_Update
     , account_book_flow_id
     , cast(null as string) as raltion_no              
     , gst_rate
     , 'SAP'                as source_system
     , sap_ar_account_id    as sap_customer_id
     
     
from ard
where has_sap = 'Y';

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail USING DELTA AS
with ewd as (
select NULLIF(f1.trans_time, '')                                             as order_date_special_define 
     , NULLIF(case
                  when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
                      then nvl(a.redressBCInPCC, substr(a.STATUS_TIME, 1, 10))
                  else substr(a.STATUS_TIME, 1, 10)
                  end, '')                                                   as transaction_date
     , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')      as transaction_month
     , a.company_name                                                        as customer_name       
     , a.customer_group                                                      as customer_group      
     , a.DICT_NAME_CustomerGroup                                             as customer_group_name 
     , a.category                                                            as category_type       
     , a.DICT_NAME_Category                                                  as category_name       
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
     , a.GALAXY_ORDER_NO                                                     as galaxy_order_no 
     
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
     , a.account_book_flow_id
     , case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.tax_invoice_or_credit_note_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.admin_fee_invoice_no is not null and length(a.admin_fee_invoice_no) > 0
               and a.invoice_no is not null and length(a.invoice_no) > 0 
               then a.admin_fee_invoice_no || '/' || a.invoice_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.invoice_no is not null and length(a.invoice_no) > 0
               then a.invoice_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.admin_fee_invoice_no is not null and length(a.admin_fee_invoice_no) > 0
               then a.admin_fee_invoice_no
           else ''
    end                                                                      as tax_invoice_or_credit_note_no
     
     
     , a.admin_fee_invoice_no                                                as Tax_Invoice_Number
     , a.Admin_Fee                                                           as admin_fee            
     , a.Admin_Fee_before_GST                                                as admin_fee_before_gst 
     , a.Admin_Fee_GST_Amount                                                as admin_fee_gst_amount 
     , g.relation_no                                                         as relation_no          
     , concat(b.gst_rate, '%')                                                  gst_rate
     
     , a.tran_type                                                           as src_tran_type               
     , a.STATUS_TIME                                                         as src_status_time             
     , a.CREATE_TIME                                                         as src_create_time             
     , a.SOURCE_TRANSACTION_TIME                                             as src_source_transaction_time 
     , a.has_psft                                                                                           
     , a.has_sap                                                                                            
     , a.sap_ewallet_id                                                                                     
     , a.sap_commission_invoice_no                                                                          
     , a.sap_fliptopup_invoice_no                                                                           
from parms.silver_job_sit_fct_acct_book_flow_di a
         left outer join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
      group by order_No) b
     on case
            when a.tran_type in
                 ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL', 'OFFLINE_TOPUP', 'ONLINE_TOPUP')
                then a.invoice_no
            else a.order_No end = b.order_No

         left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
                    ) f1
                   on a.order_No = f1.order_No
         left join
     (select distinct filename, relation_no
      from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge) g
     on a.filename = g.filename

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
     , customer_name
     , customer_group
     , customer_group_name
     , category_type
     , category_name
     , people_soft_customer_id
     , pams_customer_id
     , galaxy_customer_id
     , transaction_type
     , invoice_date
     , invoice_number
     , pams_order_no
     , galaxy_order_no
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
     , account_book_flow_id
     , tax_invoice_or_credit_note_no
     , Tax_Invoice_Number
     , admin_fee
     , admin_fee_before_gst
     , admin_fee_gst_amount
     , relation_no
     , gst_rate
     , 'PSFT'               as source_system        
     , cast(null as string) as sap_customer_id      
     , cast(null as string) as fliptopup_invoice_no 
     
from ewd
where has_psft = 'Y'

union all
select distinct order_date_special_define
     
     , NULLIF(substr(src_status_time, 1, 10), '') as transaction_date
     , transaction_month
     , customer_name
     , customer_group
     , customer_group_name
     , category_type
     , category_name
     , cast(null as string)                       as people_soft_customer_id 
     , pams_customer_id
     , galaxy_customer_id
     , transaction_type
     
     , NULLIF(case
                  when src_tran_type = 'OFFLINE_TOPUP'
                      then src_source_transaction_time
                  else src_create_time
                  end, '')                        as invoice_date
     
     , case
           when src_tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
               then sap_commission_invoice_no
           else invoice_number
    end                                           as invoice_number
     , pams_order_no
     , galaxy_order_no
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
     , account_book_flow_id
     
     , case
           when src_tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                  'COMMISSION_KICK_BACK_REVERSAL')
               then cast(null as string)
           else tax_invoice_or_credit_note_no
    end                                           as tax_invoice_or_credit_note_no
     , Tax_Invoice_Number
     , admin_fee
     , admin_fee_before_gst
     , admin_fee_gst_amount
     , cast(null as string)                       as relation_no             
     , gst_rate
     , 'SAP'                                      as source_system
     , sap_ewallet_id                             as sap_customer_id
     
     , case
           when src_tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
               then sap_fliptopup_invoice_no
    end                                           as fliptopup_invoice_no
     
from ewd
where has_sap = 'Y'
  and src_tran_type not in ('FLIPTOPUP_KICK_BACK', 'FLIPTOPUP_RETURN') 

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

        ,
       Tax_Invoice_Number,
       Admin_Fee,
       Admin_Fee_before_GST,
       Admin_Fee_GST_Amount,
       null                    relation_no,
       concat(b.gst_rate, '%') gst_rate,
       'PSFT'                  source_system,        
       cast(null as string)    sap_customer_id,      
       cast(null as string)    fliptopup_invoice_no
from parms.silver_job_sit_report_ta_ewallet_account_balance_detail_support a
         left outer join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
      group by order_No) b
     on a.pams_order_no = b.order_No
         left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
                    ) f1
                   on a.pams_order_no = f1.order_No
;
