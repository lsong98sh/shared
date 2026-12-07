-- ---------------------------------------------------------------------------
-- key      : S026
-- job      : pams_reports_balance_ta_report_3.7
-- layer    : gold
-- variant  : legacy
-- target(s): parms.gold_report_bmereport_report_ta_ar_account_balance_summary_ta, parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta, parms.gold_report_bmereport_report_ta_ar_account_balance_detail_ta, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta, parms.gold_report_bmereport_report_tax_invoice_ta, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta
-- baseline : toolkit/_baseline/prd_dataworks/pams_reports_balance_ta_report_3.7.sql
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'pipes': 20, 'decode': 8, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 24, 'datefunc': 33, 'trunc': 0, 'star': 3, 'append_insert': 6, 'dropped_ddl': 1, 'create_like_skipped': 1}
-- ---------------------------------------------------------------------------
-- 列名对齐 : gold_report_bmereport_report_ta_ar_account_balance_summary_ta: 13->14 补 id; gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta: 12->13 补 id; gold_report_bmereport_report_ta_ar_account_balance_detail_ta: 27->28 补 id; gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta: 30->31 补 id; gold_report_bmereport_report_tax_invoice_ta: 列数不匹配 n=22 契约=24(期望 23)，跳过; silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix: no FROM
CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ar_account_balance_summary_ta USING DELTA AS
select
  NULL AS `id`,
  to_date(a.transaction_date, 'yyyy-MM-dd') AS `transaction_date`,
  a.transaction_month AS `transaction_month`,
  b.pre_balance AS `opening_balance`,
  a.payment AS `payment`,
  a.utilized_amount AS `utilized_amount`,
  c.CUR_BALANCE AS `closing_balance`,
  case when length(a.credit_limit) = 0 then null else a.credit_limit end AS `credit_limit`,
  a.ta_id AS `main_ta_id`,
  getdate() AS `create_time`,
  getdate() AS `update_time`,
  a.company_name AS `customer_name`,
  a.ta_id AS `pams_customer_id`,
  a.Sales_Update AS `sales_update`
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
           
      from parms.silver_job_sit_fct_acct_book_flow_di a
      where a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
        and a.status = 'A'
        and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) group by substr(a.STATUS_TIME, 1, 10)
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
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) ) t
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
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) ) t
      where rm = 1) c
     on a.transaction_date = c.transaction_date
         and a.transaction_month = c.transaction_month
         and coalesce(a.ta_id, -1) = coalesce(c.ta_id, -1)
         and coalesce(a.company_name, -1) = coalesce(c.company_name, -1)
         and coalesce(a.credit_limit, 0) = coalesce(c.credit_limit, 0);

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta USING DELTA AS
select
  NULL AS `id`,
  NULLIF(a.transaction_date, '') AS `transaction_date`,
  a.transaction_month AS `transaction_month`,
  b.pre_balance AS `opening_balance`,
  a.payment AS `payment`,
  a.utilized_amount AS `utilized_amount`,
  c.CUR_BALANCE AS `closing_balance`,
  CASE WHEN a.ewallet_fixed_threshold = '' THEN '0' ELSE a.ewallet_fixed_threshold END AS `threshold`,
  a.ta_id AS `main_ta_id`,
  getdate() AS `create_time`,
  getdate() AS `update_time`,
  a.company_name AS `customer_name`,
  a.ta_id AS `pams_customer_id`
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
           
      from parms.silver_job_sit_fct_acct_book_flow_di_update_transaction_date a
      where a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
        and a.status = 'A'
        and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) group by substr(a.STATUS_TIME, 1, 10)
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
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) ) t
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
              and (a.trans_status is null or a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')) ) t
      where rm = 1) c
     on a.transaction_date = c.transaction_date
         and a.transaction_month = c.transaction_month
         and coalesce(a.ta_id, -1) = coalesce(c.ta_id, -1)
         and coalesce(a.company_name, -1) = coalesce(c.company_name, -1)
         and coalesce(a.ewallet_fixed_threshold, 0) = coalesce(c.ewallet_fixed_threshold, 0);

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ar_account_balance_detail_ta USING DELTA AS
select
  NULL AS `id`,
  NULLIF(substr(a.STATUS_TIME, 1, 10), '') AS `transaction_date`,
  date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') AS `transaction_month`,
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
  CASE WHEN a.credit_limit = '' THEN '0' ELSE a.credit_limit END AS `credit_limit`,
  a.company_name AS `customer_name`,
  a.ta_id AS `pams_customer_id`,
  case
           when a.TRAN_TYPE = 'REFRESH'
               then a.cur_balance - a.pre_balance
           else 0
    end AS `sales_update`,
  a.account_book_flow_id AS `account_book_flow_id`,
  g.relation_No AS `relation_no`,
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

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta USING DELTA AS
select
  NULL AS `id`,
  NULLIF(f1.trans_time, '') AS `transaction_date`,
  NULLIF(substr(a.STATUS_TIME, 1, 10), '') AS `transaction_month`,
  date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') AS `transaction_type`,
  case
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
    end AS `invoice_date`,
  NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  else a.CREATE_TIME
                  end, '') AS `invoice_number`,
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
    end AS `pams_order_no`,
  a.order_no AS `galaxy_order_no`,
  a.GALAXY_ORDER_NO AS `invoice_amount_exc_gst`,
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
           else a.GST_AMOUNT
           end AS `invoice_amount_inc_gst`,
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
           else a.CHARGE
           end AS `ta_reference_no`,
  case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then a.external_order_no
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then a.reference_no
           else ''
    end AS `main_ta_id`,
  a.ta_id AS `create_time`,
  getdate() AS `update_time`,
  getdate() AS `commission_amount_exc_gst`,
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
               then a.gst_amount
           else 0
           end AS `commission_amount_inc_gst`,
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
           end AS `closing_balance`,
  a.CUR_BALANCE AS `threshold`,
  CASE WHEN a.ewallet_fixed_threshold = '' THEN '0' ELSE a.ewallet_fixed_threshold END AS `opening_balance`,
  a.PRE_BALANCE AS `customer_name`,
  a.company_name AS `pams_customer_id`,
  a.ta_id AS `account_book_flow_id`,
  a.account_book_flow_id AS `tax_invoice_or_credit_note_no`,
  case
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.admin_fee_invoice_no is not null
               and a.invoice_no is not null 
               then concat(concat(a.admin_fee_invoice_no, '/'), a.invoice_no)
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.invoice_no is not null
               then a.invoice_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               and a.admin_fee_invoice_no is not null
               then a.admin_fee_invoice_no
           else ''
    end AS `admin_fee_exc_gst`,
  a.Admin_Fee AS `admin_fee_gst`,
  a.Admin_Fee_before_GST AS `admin_fee_inc_gst`,
  a.Admin_Fee_GST_Amount AS `trans_time`,
  g.relation_no AS `relation_no`,
  concat(f.gst_rate, '%') AS `gst_rate`
from parms.silver_job_sit_fct_acct_book_flow_di a
         left join (select distinct order_No, trans_time
                    from parms.silver_job_sit_correct_trans_order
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
    ) ;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_tax_invoice_ta USING DELTA AS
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
                  else a.SOURCE_TRANSACTION_TIME
                  end, '')                                              as payment_date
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
               concat(concat(concat(concat(case
                   when a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
                       then a.peoplesoft_ar_account_id
                   when a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
                       then a.peoplesoft_ewallet_id
                   else ''
                   end, ' - Top up prepayment for '), CASE WHEN substr(a.create_time, 6, 2) = '01' THEN 'Jan' WHEN substr(a.create_time, 6, 2) = '02' THEN 'Feb' WHEN substr(a.create_time, 6, 2) = '03' THEN 'Mar' WHEN substr(a.create_time, 6, 2) = '04' THEN 'Apr' WHEN substr(a.create_time, 6, 2) = '05' THEN 'May' WHEN substr(a.create_time, 6, 2) = '06' THEN 'Jun' WHEN substr(a.create_time, 6, 2) = '07' THEN 'Jul' WHEN substr(a.create_time, 6, 2) = '08' THEN 'Aug' WHEN substr(a.create_time, 6, 2) = '09' THEN 'Sep' WHEN substr(a.create_time, 6, 2) = '10' THEN 'Oct' WHEN substr(a.create_time, 6, 2) = '11' THEN 'Nov' WHEN substr(a.create_time, 6, 2) = '12' THEN 'Dec' ELSE NULL END), ' '), substr(a.create_time, 1, 4))
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               then concat(concat(concat(concat(a.peoplesoft_ewallet_id, ' - Withdrawal for '), CASE WHEN substr(a.create_time, 6, 2) = '01' THEN 'Jan' WHEN substr(a.create_time, 6, 2) = '02' THEN 'Feb' WHEN substr(a.create_time, 6, 2) = '03' THEN 'Mar' WHEN substr(a.create_time, 6, 2) = '04' THEN 'Apr' WHEN substr(a.create_time, 6, 2) = '05' THEN 'May' WHEN substr(a.create_time, 6, 2) = '06' THEN 'Jun' WHEN substr(a.create_time, 6, 2) = '07' THEN 'Jul' WHEN substr(a.create_time, 6, 2) = '08' THEN 'Aug' WHEN substr(a.create_time, 6, 2) = '09' THEN 'Sep' WHEN substr(a.create_time, 6, 2) = '10' THEN 'Oct' WHEN substr(a.create_time, 6, 2) = '11' THEN 'Nov' WHEN substr(a.create_time, 6, 2) = '12' THEN 'Dec' ELSE NULL END), ' '), substr(a.create_time, 1, 4))
           else a.SOURCE_TRANSACTION_DESC
    end                                                                 as item_description
     , concat(cast(round(cast(b.gst_rate as double)) as int), '%')            as gst_rate
     , null                                                             as incentive_amount_exc_gst
     , null                                                             as incentive_gst_amount
     , null                                                             as incentive_amount_inc_gst
     , a.account_book_flow_id
     
     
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
                  else a.SOURCE_TRANSACTION_TIME
                  end, '')                                              as payment_date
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
               concat(concat(concat(concat(case
                   when a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
                       then a.peoplesoft_ar_account_id
                   when a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
                       then a.peoplesoft_ewallet_id
                   else ''
                   end, ' - Top up prepayment for '), CASE WHEN substr(a.create_time, 6, 2) = '01' THEN 'Jan' WHEN substr(a.create_time, 6, 2) = '02' THEN 'Feb' WHEN substr(a.create_time, 6, 2) = '03' THEN 'Mar' WHEN substr(a.create_time, 6, 2) = '04' THEN 'Apr' WHEN substr(a.create_time, 6, 2) = '05' THEN 'May' WHEN substr(a.create_time, 6, 2) = '06' THEN 'Jun' WHEN substr(a.create_time, 6, 2) = '07' THEN 'Jul' WHEN substr(a.create_time, 6, 2) = '08' THEN 'Aug' WHEN substr(a.create_time, 6, 2) = '09' THEN 'Sep' WHEN substr(a.create_time, 6, 2) = '10' THEN 'Oct' WHEN substr(a.create_time, 6, 2) = '11' THEN 'Nov' WHEN substr(a.create_time, 6, 2) = '12' THEN 'Dec' ELSE NULL END), ' '), substr(a.create_time, 1, 4))
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               then concat(concat(concat(concat(a.peoplesoft_ewallet_id, ' - Withdrawal admin fee for '), CASE WHEN substr(a.create_time, 6, 2) = '01' THEN 'Jan' WHEN substr(a.create_time, 6, 2) = '02' THEN 'Feb' WHEN substr(a.create_time, 6, 2) = '03' THEN 'Mar' WHEN substr(a.create_time, 6, 2) = '04' THEN 'Apr' WHEN substr(a.create_time, 6, 2) = '05' THEN 'May' WHEN substr(a.create_time, 6, 2) = '06' THEN 'Jun' WHEN substr(a.create_time, 6, 2) = '07' THEN 'Jul' WHEN substr(a.create_time, 6, 2) = '08' THEN 'Aug' WHEN substr(a.create_time, 6, 2) = '09' THEN 'Sep' WHEN substr(a.create_time, 6, 2) = '10' THEN 'Oct' WHEN substr(a.create_time, 6, 2) = '11' THEN 'Nov' WHEN substr(a.create_time, 6, 2) = '12' THEN 'Dec' ELSE NULL END), ' '), substr(a.create_time, 1, 4))
           else a.SOURCE_TRANSACTION_DESC
    end                                                                 as item_description
     , concat(cast(round(cast(b.gst_rate as double)) as int), '%')            as gst_code
     , null                                                             as incentive_amount_exc_gst
     , null                                                             as incentive_gst_amount
     , null                                                             as incentive_amount_inc_gst
     , a.account_book_flow_id
     
     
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
  and a.status = 'A' ;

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
       '7%' gst_rate;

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
       '7%' gst_rate;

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
       '7%' gst_rate;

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
       '7%' gst_rate;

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
       '7%' gst_rate;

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
       '7%' gst_rate;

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
       '7%' gst_rate;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta USING DELTA AS
select `order_date_special_define`, `transaction_date`, `transaction_month`, `transaction_type`, `invoice_date`, `invoice_number`, `pams_order_no`, `galaxy_order_no`, `invoice_amount_exc_gst`, `invoice_gst_amount`, `invoice_amount_inc_gst`, `ta_reference_no`, `main_ta_id`, `create_time`, `update_time`, `commission_amount_exc_gst`, `commission_gst_amount`, `commission_amount_inc_gst`, `closing_balance`, `threshold`, `opening_balance`, `customer_name`, `pams_customer_id`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `fliptopup_invoice_no` from parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta
where (pams_order_No not in ('BME211209002678', 'BME211213001530', 'BME211213000261')
    or pams_order_No is null) union all
select `order_date_special_define`, `transaction_date`, `transaction_month`, `transaction_type`, `invoice_date`, `invoice_number`, `pams_order_no`, `galaxy_order_no`, `invoice_amount_exc_gst`, `invoice_gst_amount`, `invoice_amount_inc_gst`, `ta_reference_no`, `main_ta_id`, `create_time`, `update_time`, `commission_amount_exc_gst`, `commission_gst_amount`, `commission_amount_inc_gst`, `closing_balance`, `threshold`, `opening_balance`, `customer_name`, `pams_customer_id`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `fliptopup_invoice_no` from parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta
where pams_order_No in ('BME211209002678', 'BME211213001530', 'BME211213000261')
  and transaction_type not in ('Fixed Commission Payout', 'Fixed Commission Return') union all
select `order_date_special_define`, `transaction_date`, `transaction_month`, `transaction_type`, `invoice_date`, `invoice_number`, `pams_order_no`, `galaxy_order_no`, `invoice_amount_exc_gst`, `invoice_gst_amount`, `invoice_amount_inc_gst`, `ta_reference_no`, `main_ta_id`, `create_time`, `update_time`, `commission_amount_exc_gst`, `commission_gst_amount`, `commission_amount_inc_gst`, `closing_balance`, `threshold`, `opening_balance`, `customer_name`, `pams_customer_id`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `fliptopup_invoice_no` from parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_ta_spec_fix
;
