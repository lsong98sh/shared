-- ---------------------------------------------------------------------------
-- key      : S024
-- job      : pams_reports_balance_report_3.3.1
-- layer    : gold
-- variant  : legacy
-- target(s): parms.gold_report_bmereport_report_ta_ar_account_balance_summary, parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary, parms.gold_report_bmereport_report_ta_ar_account_balance_detail, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail
-- baseline : toolkit/_baseline/prd_dataworks/pams_reports_balance_report_3.3.1.sql
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'pipes': 2, 'decode': 3, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 70, 'datefunc': 29, 'trunc': 0, 'star': 0}
-- ---------------------------------------------------------------------------
-- 列名对齐 : gold_report_bmereport_report_ta_ar_account_balance_summary: 19->20 补 id; gold_report_bmereport_report_ta_ewallet_account_balance_summary: 17->18 补 id; gold_report_bmereport_report_ta_ar_account_balance_detail: 32->33 补 id; gold_report_bmereport_report_ta_ewallet_account_balance_detail: 列数不匹配 n=37 契约=37(期望 36)，跳过
CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ar_account_balance_summary USING DELTA AS
select
  NULL AS `id`,
  to_date(a.transaction_date, 'yyyy-MM-dd') AS `transaction_date`,
  a.transaction_month AS `transaction_month`,
  a.company_name AS `category_type`,
  a.customer_group AS `category_name`,
  a.DICT_NAME_CustomerGroup AS `customer_group`,
  a.category AS `customer_group_name`,
  a.DICT_NAME_Category AS `customer_name`,
  a.peoplesoft_ar_account_id AS `people_soft_customer_id`,
  a.ta_id AS `pams_customer_id`,
  b.pre_balance AS `opening_balance`,
  a.payment AS `payment`,
  a.utilized_amount AS `utilized_amount`,
  c.CUR_BALANCE AS `closing_balance`,
  case
           when length(a.ar_fixed_threshold) = 0
               then null
           else a.ar_fixed_threshold end AS `threshold`,
  case
           when length(a.credit_limit) = 0
               then null
           else a.credit_limit end AS `credit_limit`,
  a.ta_id AS `main_ta_id`,
  getdate() AS `create_time`,
  getdate() AS `update_time`,
  a.Sales_Update AS `sales_update`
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
      from parms.silver_job_sit_fct_acct_book_flow_di a
      where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
        and a.status = 'A'
        and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) group by substr(a.STATUS_TIME, 1, 10)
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
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) ) t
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
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) ) t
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
         and coalesce(a.credit_limit, 0) = coalesce(c.credit_limit, 0);

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary USING DELTA AS
select
  NULL AS `id`,
  NULLIF(a.transaction_date, '') AS `transaction_date`,
  a.transaction_month AS `transaction_month`,
  a.company_name AS `category_type`,
  a.customer_group AS `category_name`,
  a.DICT_NAME_CustomerGroup AS `customer_group`,
  a.category AS `customer_group_name`,
  a.DICT_NAME_Category AS `customer_name`,
  a.peoplesoft_ewallet_id AS `people_soft_customer_id`,
  a.ta_id AS `pams_customer_id`,
  b.pre_balance AS `opening_balance`,
  a.payment AS `payment`,
  a.utilized_amount AS `utilized_amount`,
  c.CUR_BALANCE AS `closing_balance`,
  CASE WHEN a.ewallet_fixed_threshold = '' THEN '0' ELSE a.ewallet_fixed_threshold END AS `threshold`,
  a.ta_id AS `main_ta_id`,
  getdate() AS `create_time`,
  getdate() AS `update_time`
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
      from parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date a
      where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
        and a.status = 'A'
        and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) group by substr(a.STATUS_TIME, 1, 10)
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
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) ) t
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
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) ) t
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
         and coalesce(a.ewallet_fixed_threshold, 0) = coalesce(c.ewallet_fixed_threshold, 0);

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ar_account_balance_detail USING DELTA AS
select
  NULL AS `id`,
  NULLIF(substr(a.STATUS_TIME, 1, 10), '') AS `transaction_date`,
  date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') AS `transaction_month`,
  a.category AS `category_type`,
  a.DICT_NAME_Category AS `category_name`,
  a.company_name AS `customer_group`,
  a.customer_group AS `customer_group_name`,
  a.DICT_NAME_CustomerGroup AS `customer_name`,
  a.peoplesoft_ar_account_id AS `people_soft_customer_id`,
  a.ta_id AS `pams_customer_id`,
  case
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
    end AS `transaction_type`,
  NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  else a.CREATE_TIME
                  end, '') AS `invoice_date`,
  case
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
    end AS `invoice_number`,
  a.order_no AS `pams_order_no`,
  case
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
           end AS `invoice_amount_exc_gst`,
  case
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
           end AS `invoice_gst_amount`,
  case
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
           end AS `invoice_amount_inc_gst`,
  case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then a.external_order_no
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then a.reference_no
           else ''
    end AS `ta_reference_no`,
  a.ta_id AS `main_ta_id`,
  getdate() AS `create_time`,
  getdate() AS `update_time`,
  case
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
           end AS `commission_amount_exc_gst`,
  case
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
           end AS `commission_gst_amount`,
  case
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
           end AS `commission_amount_inc_gst`,
  a.PRE_BALANCE AS `opening_balance`,
  case
           when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then a.charge
           else null
    end AS `payment`,
  a.CUR_BALANCE AS `closing_balance`,
  CASE WHEN a.ar_fixed_threshold = '' THEN '0' ELSE a.ar_fixed_threshold END AS `threshold`,
  case when length(a.credit_limit) = 0 then null else a.credit_limit end AS `credit_limit`,
  case
           when a.TRAN_TYPE = 'REFRESH'
               then a.cur_balance - a.pre_balance
           else 0
    end AS `sales_update`,
  a.account_book_flow_id AS `account_book_flow_id`,
  g.relation_no AS `relation_no`,
  concat(f.gst_rate, '%') AS `gst_rate`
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
    ) ;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail USING DELTA AS
select NULLIF(f1.trans_time, '')
     , NULLIF(case
                  when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
                      then coalesce(a.redressBCInPCC, substr(a.STATUS_TIME, 1, 10))
                  else substr(a.STATUS_TIME, 1, 10)
                  end, '')                                                   as transaction_date
     , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM')      as transaction_month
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
                      then coalesce(a.redressBCInPCC, a.CREATE_TIME)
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
     , CASE WHEN a.ewallet_fixed_threshold = '' THEN '0' ELSE a.ewallet_fixed_threshold END as threshold
     , a.PRE_BALANCE                                                         as opening_balance
     , a.account_book_flow_id
     , case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.tax_invoice_or_credit_note_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.admin_fee_invoice_no is not null and length(a.admin_fee_invoice_no) > 0
               and a.invoice_no is not null and length(a.invoice_no) > 0 
               then concat(concat(a.admin_fee_invoice_no, '/'), a.invoice_no)
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.invoice_no is not null and length(a.invoice_no) > 0
               then a.invoice_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.admin_fee_invoice_no is not null and length(a.admin_fee_invoice_no) > 0
               then a.admin_fee_invoice_no
           else ''
    end                                                                      as tax_invoice_or_credit_note_no
     
     
     , a.admin_fee_invoice_no                                                as Tax_Invoice_Number
     , a.Admin_Fee
     , a.Admin_Fee_before_GST
     , a.Admin_Fee_GST_Amount
     , g.relation_no
     , concat(b.gst_rate, '%')                                                  gst_rate
     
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
                    from parms.silver_job_sit_correct_trans_order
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
    ) union all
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
       concat(b.gst_rate, '%') gst_rate
from parms.silver_job_sit_report_ta_ewallet_account_balance_detail_support a
         left outer join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
      group by order_No) b
     on a.pams_order_no = b.order_No
         left join (select distinct order_No, trans_time
                    from parms.silver_job_sit_correct_trans_order
                    ) f1
                   on a.pams_order_no = f1.order_No
;
