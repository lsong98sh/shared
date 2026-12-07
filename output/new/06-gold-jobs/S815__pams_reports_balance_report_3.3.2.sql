-- ---------------------------------------------------------------------------
-- key      : S815
-- job      : pams_reports_balance_report_3.3.2
-- layer    : gold
-- variant  : new
-- target(s): parms.gold_report_bmereport_report_tax_invoice, parms.gold_report_bmereport_report_detail_transaction, parms.gold_report_bmereport_report_buyer_created_tax_invoice, parms.gold_report_bmereport_report_detail_transaction, parms.gold_report_bmereport_report_detail_transaction, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail, parms.silver_job_sit_dws_detailed_transaction_report_spec_fix, parms.silver_job_sit_dws_detailed_transaction_report_spec_fix, parms.silver_job_sit_dws_detailed_transaction_report_spec_fix, parms.silver_job_sit_dws_detailed_transaction_report_spec_fix, parms.silver_job_sit_dws_detailed_transaction_report_spec_fix, parms.gold_report_bmereport_report_detail_transaction, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_spec_fix, parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_spec_fix, parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail
-- baseline : dataworks-new/_parse/code/pams_reports_balance_report_3.3.2.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'cte_insert': 2, 'trunc': 0, 'star': 6, 'datefunc': 12, 'pipes': 13, 'decode': 3, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 6, 'append_insert': 11, 'dropped_ddl': 2, 'create_like_skipped': 2}
-- ---------------------------------------------------------------------------
-- 列名对齐 : gold_report_bmereport_report_tax_invoice: 列数不匹配 n=35 契约=30(期望 29)，跳过; gold_report_bmereport_report_detail_transaction: 列数不匹配 n=44 契约=40(期望 39)，跳过; gold_report_bmereport_report_buyer_created_tax_invoice: 列数不匹配 n=26 契约=23(期望 22)，跳过; gold_report_bmereport_report_ta_ewallet_account_balance_detail: no FROM; silver_job_sit_dws_detailed_transaction_report_spec_fix: no FROM; gold_report_bmereport_report_detail_transaction: 列数不匹配 n=44 契约=40(期望 39)，跳过
CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_tax_invoice USING DELTA AS
with ti as (
select case
           when a.tran_type = 'COMMISSION_KICK_BACK'
               then 'Fixed Commission Payout'
           when a.tran_type = 'COMMISSION_KICK_BACK_REDRESSED'
               then 'Fixed Commission Payout Redressed'
           when a.tran_type = 'COMMISSION_RETURN'
               then 'Fixed Commission Return'
           when a.tran_type = 'COMMISSION_KICK_BACK_REVERSAL'
               then 'Fixed Commission Payout Reversal'
           when a.tran_type = 'OFFLINE_E_WALLET_WITHDRAWAL'
               then 'OFFLINE_WITHDRAWAL'
           when a.tran_type = 'ONLINE_E_WALLET_WITHDRAWAL'
               then 'ONLINE_WITHDRAWAL'
           else a.tran_type
    end                                                                 as TRAN_TYPE
     , a.company_name
     , a.customer_group
     , a.DICT_NAME_CustomerGroup
     , a.category
     , a.DICT_NAME_Category
     , case
           when a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
               then a.peoplesoft_ar_account_id
           when a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
               then a.peoplesoft_ewallet_id
           else ''
    end                                                                 as people_soft_customer_id
     , a.ta_id                                                          as pams_customer_id
     , case
           when a.account_book_type = 'AR_CREADIT'
               then a.galaxy_ar_credit
           when a.account_book_type in ('E_WALLET', 'CREDIT_CARD')
               then a.galaxy_ewallet
           else ''
    end                                                                 as galaxy_customer_id
     , NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  else nvl(a.redressBCInPCC, a.CREATE_TIME)
                  end, '')                                              as invoice_date
     , case
           when a.TRAN_TYPE in
                ('ONLINE_TOPUP', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                 'COMMISSION_KICK_BACK_REVERSAL', 'OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               then a.invoice_no
           else a.source_invoice_no
    end                                                                 as invoice_number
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
     
     , cast(round(cast(b.gst_rate as double)) as int) || '%'            as gst_code
     
     , a.BEF_GST_AMOUNT                                                 as invoice_amount_exc_gst
     
     , a.GST_AMOUNT                                                     as invoice_gst_amount
     
     , a.CHARGE                                                         as invoice_amount_inc_gst
      , NULLIF(case
                  when a.TRAN_TYPE in
                       ('ONLINE_TOPUP', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                        'COMMISSION_KICK_BACK_REVERSAL')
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
               then a.bef_gst_amount
           else 0
           end                                                          as incentive_amount_exc_gst
     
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
               then a.gst_amount
           else 0
           end                                                          as incentive_gst_amount

     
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
               then a.charge
           else 0
           end                                                          as incentive_amount_inc_gst
     , a.account_book_flow_id
     
     
     
     , a.admin_fee_invoice_no                                           as Tax_Invoice_Number
     , null                                                                Admin_Fee
     , null                                                                Admin_Fee_before_GST
     , null                                                                Admin_Fee_GST_Amount
     
     , 'MAIN'                                                           as sap_seg              
     , a.tran_type                                                      as sap_tran_type        
     , a.ACCOUNT_BOOK_TYPE                                              as sap_book_type        
     , a.CREATE_TIME                                                    as sap_flow_create_time 
     , a.SOURCE_TRANSACTION_TIME                                        as sap_source_txn_time  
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
  and a.status = 'A'


  and a.tran_type not in
      ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
union all
select case
           when a.tran_type = 'COMMISSION_KICK_BACK'
               then 'Fixed Commission Payout'
           when a.tran_type = 'COMMISSION_KICK_BACK_REDRESSED'
               then 'Fixed Commission Payout Redressed'
           when a.tran_type = 'COMMISSION_RETURN'
               then 'Fixed Commission Return'
           when a.tran_type = 'COMMISSION_KICK_BACK_REVERSAL'
               then 'Fixed Commission Payout Reversal'
           when a.tran_type = 'OFFLINE_E_WALLET_WITHDRAWAL'
               then 'OFFLINE_WITHDRAWAL'
           when a.tran_type = 'ONLINE_E_WALLET_WITHDRAWAL'
               then 'ONLINE_WITHDRAWAL'
           else a.tran_type
    end                                                                 as TRAN_TYPE
     , a.company_name
     , a.customer_group
     , a.DICT_NAME_CustomerGroup
     , a.category
     , a.DICT_NAME_Category
     , case
           when a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
               then a.peoplesoft_ar_account_id
           when a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
               then a.peoplesoft_ewallet_id
           else ''
    end                                                                 as people_soft_customer_id
     , a.ta_id                                                          as pams_customer_id
     , case
           when a.account_book_type = 'AR_CREADIT'
               then a.galaxy_ar_credit
           when a.account_book_type in ('E_WALLET', 'CREDIT_CARD')
               then a.galaxy_ewallet
           else ''
    end                                                                 as galaxy_customer_id
     , NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  else nvl(a.redressBCInPCC, a.CREATE_TIME)
                  end, '')                                              as invoice_date
     , case
           when a.TRAN_TYPE in
                ('ONLINE_TOPUP', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                 'COMMISSION_KICK_BACK_REVERSAL')
               then a.invoice_no
           when a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL') and a.admin_fee is not null
               then a.admin_fee_invoice_no
           else a.invoice_no
    end                                                                 as invoice_number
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
     
     , a.Admin_Fee_before_GST                                           as invoice_amount_exc_gst
     
     , a.Admin_Fee_GST_Amount                                           as invoice_gst_amount
     
     , a.Admin_Fee                                                      as invoice_amount_inc_gst
     , NULLIF(case
                  when a.TRAN_TYPE in
                       ('ONLINE_TOPUP', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                        'COMMISSION_KICK_BACK_REVERSAL')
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
               then a.bef_gst_amount
           else 0
           end                                                          as incentive_amount_exc_gst
     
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
               then a.gst_amount
           else 0
           end                                                          as incentive_gst_amount

     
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
               then a.charge
           else 0
           end                                                          as incentive_amount_inc_gst
     , a.account_book_flow_id
     
     
     
     , a.admin_fee_invoice_no                                           as Tax_Invoice_Number
     , null                                                                Admin_Fee
     , null                                                                Admin_Fee_before_GST
     , null                                                                Admin_Fee_GST_Amount
     
     , 'ADMIN_FEE'                                                      as sap_seg              
     , a.tran_type                                                      as sap_tran_type        
     , a.ACCOUNT_BOOK_TYPE                                              as sap_book_type        
     , a.CREATE_TIME                                                    as sap_flow_create_time 
     , a.SOURCE_TRANSACTION_TIME                                        as sap_source_txn_time  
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

         left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
                    ) f1
                   on a.order_No = f1.order_No

where a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
  and a.admin_fee is not null 
  and a.CHARGE <> 0
  and a.status = 'A'
  and a.tran_type not in
      ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
)
select TRAN_TYPE
     , company_name
     , customer_group
     , DICT_NAME_CustomerGroup
     , category
     , DICT_NAME_Category
     , people_soft_customer_id
     , pams_customer_id
     , galaxy_customer_id
     , invoice_date
     , invoice_number
     , item_description
     , gst_code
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
     , incentive_amount_exc_gst
     , incentive_gst_amount
     , incentive_amount_inc_gst
     , account_book_flow_id
     , Tax_Invoice_Number
     , Admin_Fee
     , Admin_Fee_before_GST
     , Admin_Fee_GST_Amount
     , 'PSFT'                                                           as source_system        
     , cast(null as string)                                             as sap_customer_id      
     , cast(null as string)                                             as fliptopup_invoice_no 
     
from ti
where has_psft = 'Y' 
union all



select distinct TRAN_TYPE
     , company_name
     , customer_group
     , DICT_NAME_CustomerGroup
     , category
     , DICT_NAME_Category
     , cast(null as string)                                             as people_soft_customer_id 
     , pams_customer_id
     , galaxy_customer_id
     , NULLIF(case
                  when sap_tran_type = 'OFFLINE_TOPUP'
                      then sap_source_txn_time
                  else sap_flow_create_time
                  end, '')                                              as invoice_date            
     , invoice_number
     , case
           when sap_tran_type in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then
               concat(concat(concat(concat(case
                   when sap_book_type = 'AR_CREDIT'
                       then sap_ar_account_id
                   when sap_book_type = 'E_WALLET'
                       then sap_ewallet_id
                   else ''
                   end, ' - Top up prepayment for '), CASE WHEN substr(sap_flow_create_time, 6, 2) = '01' THEN 'Jan' WHEN substr(sap_flow_create_time, 6, 2) = '02' THEN 'Feb' WHEN substr(sap_flow_create_time, 6, 2) = '03' THEN 'Mar' WHEN substr(sap_flow_create_time, 6, 2) = '04' THEN 'Apr' WHEN substr(sap_flow_create_time, 6, 2) = '05' THEN 'May' WHEN substr(sap_flow_create_time, 6, 2) = '06' THEN 'Jun' WHEN substr(sap_flow_create_time, 6, 2) = '07' THEN 'Jul' WHEN substr(sap_flow_create_time, 6, 2) = '08' THEN 'Aug' WHEN substr(sap_flow_create_time, 6, 2) = '09' THEN 'Sep' WHEN substr(sap_flow_create_time, 6, 2) = '10' THEN 'Oct' WHEN substr(sap_flow_create_time, 6, 2) = '11' THEN 'Nov' WHEN substr(sap_flow_create_time, 6, 2) = '12' THEN 'Dec' ELSE NULL END), ' '), substr(sap_flow_create_time, 1, 4))
           when sap_tran_type in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               then concat(concat(concat(concat(sap_ewallet_id, case when sap_seg = 'ADMIN_FEE' then ' - Withdrawal admin fee for ' else ' - Withdrawal for ' end), CASE WHEN substr(sap_flow_create_time, 6, 2) = '01' THEN 'Jan' WHEN substr(sap_flow_create_time, 6, 2) = '02' THEN 'Feb' WHEN substr(sap_flow_create_time, 6, 2) = '03' THEN 'Mar' WHEN substr(sap_flow_create_time, 6, 2) = '04' THEN 'Apr' WHEN substr(sap_flow_create_time, 6, 2) = '05' THEN 'May' WHEN substr(sap_flow_create_time, 6, 2) = '06' THEN 'Jun' WHEN substr(sap_flow_create_time, 6, 2) = '07' THEN 'Jul' WHEN substr(sap_flow_create_time, 6, 2) = '08' THEN 'Aug' WHEN substr(sap_flow_create_time, 6, 2) = '09' THEN 'Sep' WHEN substr(sap_flow_create_time, 6, 2) = '10' THEN 'Oct' WHEN substr(sap_flow_create_time, 6, 2) = '11' THEN 'Nov' WHEN substr(sap_flow_create_time, 6, 2) = '12' THEN 'Dec' ELSE NULL END), ' '), substr(sap_flow_create_time, 1, 4))
           else item_description
    end                                                                 as item_description        
     , gst_code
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
     , incentive_amount_exc_gst
     , incentive_gst_amount
     , incentive_amount_inc_gst
     , account_book_flow_id
     , Tax_Invoice_Number
     , Admin_Fee
     , Admin_Fee_before_GST
     , Admin_Fee_GST_Amount
     , 'SAP'                                                            as source_system           
     , case
           when sap_book_type = 'AR_CREDIT'
               then sap_ar_account_id
           else sap_ewallet_id
    end                                                                 as sap_customer_id         
     , cast(null as string)                                             as fliptopup_invoice_no    
     
from ti
where has_sap = 'Y' 
union all




select distinct a.tran_type                                             as type
     , a.company_name
     , a.customer_group
     , a.DICT_NAME_CustomerGroup
     , a.category
     , a.DICT_NAME_Category
     , cast(null as string)                                             as people_soft_customer_id
     , a.ta_id                                                          as pams_customer_id
     , a.galaxy_ewallet                                                 as galaxy_customer_id
     , NULLIF(coalesce(bci.invoice_date, a.CREATE_TIME), '')                 as invoice_date
     , cast(null as string)                                             as invoice_number
     , concat(concat(concat(concat(a.sap_ewallet_id, case
           when a.tran_type = 'FLIPTOPUP_KICK_BACK'
               then ' - Top up prepayment (commission) for '
           else ' - Top up prepayment reversal (commission refund) for '
           end), CASE WHEN substr(a.create_time, 6, 2) = '01' THEN 'Jan' WHEN substr(a.create_time, 6, 2) = '02' THEN 'Feb' WHEN substr(a.create_time, 6, 2) = '03' THEN 'Mar' WHEN substr(a.create_time, 6, 2) = '04' THEN 'Apr' WHEN substr(a.create_time, 6, 2) = '05' THEN 'May' WHEN substr(a.create_time, 6, 2) = '06' THEN 'Jun' WHEN substr(a.create_time, 6, 2) = '07' THEN 'Jul' WHEN substr(a.create_time, 6, 2) = '08' THEN 'Aug' WHEN substr(a.create_time, 6, 2) = '09' THEN 'Sep' WHEN substr(a.create_time, 6, 2) = '10' THEN 'Oct' WHEN substr(a.create_time, 6, 2) = '11' THEN 'Nov' WHEN substr(a.create_time, 6, 2) = '12' THEN 'Dec' ELSE NULL END), ' '), substr(a.create_time, 1, 4))                                      as item_description
     , concat(cast(round(cast(g.gst_rate as double)) as int), '%')            as gst_code
     , if(a.tran_type = 'FLIPTOPUP_RETURN', -1, 1) * abs(a.BEF_GST_AMOUNT) as invoice_amount_exc_gst
     , if(a.tran_type = 'FLIPTOPUP_RETURN', -1, 1) * abs(a.GST_AMOUNT)     as invoice_gst_amount
     , if(a.tran_type = 'FLIPTOPUP_RETURN', -1, 1) * abs(a.CHARGE)         as invoice_amount_inc_gst
     , NULLIF(a.CREATE_TIME, '')                                        as payment_date
     , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as payment_month
     , 'Commission'                                                     as payment_type
     , a.TRANSACTION_ID                                                 as payment_id
     , fs.reference_no                                                  as payment_reference_id 
     , a.ta_id                                                          as main_ta_id
     , getdate()                                                        as create_time
     , getdate()                                                        as update_time
     , 0                                                                as incentive_amount_exc_gst
     , 0                                                                as incentive_gst_amount
     , 0                                                                as incentive_amount_inc_gst
     , a.account_book_flow_id
     , cast(null as string)                                             as Tax_Invoice_Number
     , null                                                                Admin_Fee
     , null                                                                Admin_Fee_before_GST
     , null                                                                Admin_Fee_GST_Amount
     , 'SAP'                                                            as source_system
     , a.sap_ewallet_id                                                 as sap_customer_id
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
where a.tran_type in ('FLIPTOPUP_KICK_BACK', 'FLIPTOPUP_RETURN')
  and a.ACCOUNT_BOOK_TYPE = 'E_WALLET' 
  and a.has_sap = 'Y'
  and a.status = 'A'
  and a.CHARGE <> 0
union all

select case
           when type = 'OFFLINE_E_WALLET_WITHDRAWAL'
               then 'OFFLINE_WITHDRAWAL'
           when type = 'ONLINE_E_WALLET_WITHDRAWAL'
               then 'ONLINE_WITHDRAWAL'
           else type end as type,
       customer_name,
       customer_group,
       customer_group_name,
       category_type,
       category_name,
       people_soft_customer_id,
       cast(pams_customer_id as bigint),
       galaxy_customer_id,
       NULLIF(invoice_date, ''),
       invoice_number,
       item_description,
       gst_code,
       invoice_amount_exc_gst,
       gst_amount,
       invoice_amount_inc_gst,
       NULLIF(payment_date, ''),
       cast(payment_month as string),
       payment_type,
       payment_id,
       payment_reference_id,
       cast(main_ta_id as bigint),
       getdate()         as create_time,
       getdate()         as update_time,
       incentive_amount_exc_gst,
       incentive_gst_amount,
       incentive_amount_inc_gst,
       account_book_flow_id,

       Tax_Invoice_Number,
       Admin_Fee,
       Admin_Fee_before_GST,
       Admin_Fee_GST_Amount,
       'PSFT'               as source_system,        
       cast(null as string) as sap_customer_id,      
       cast(null as string) as fliptopup_invoice_no
from parms.silver_job_sit_report_tax_invoice_support
;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_detail_transaction USING DELTA AS
with dt_base as (
select NULLIF(f1.trans_time, '')                                        as order_date_special_define 
     , NULLIF(case
                  when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
                      then nvl(a.redressBCInPCC, substr(a.STATUS_TIME, 1, 10))
                  else substr(a.STATUS_TIME, 1, 10)
                  end, '')                                              as transaction_date
     , date_format(to_timestamp(a.STATUS_TIME, 'yyyy-MM-dd HH:mm:ss'), 'yyyyMM') as transaction_month
     , NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
                      then nvl(a.redressBCInPCC, a.CREATE_TIME)
                  else a.CREATE_TIME
                  end, '')                                              as invoice_date
     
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
           when a.TRAN_TYPE = 'OFFLINE_E_WALLET_WITHDRAWAL'
               then 'OFFLINE_WITHDRAWAL'
           when a.TRAN_TYPE = 'ONLINE_E_WALLET_WITHDRAWAL'
               then 'ONLINE_WITHDRAWAL'
           else a.tran_type
    end                                                                 as transaction_type
     , a.category
     , a.DICT_NAME_Category
     , a.customer_group
     , a.DICT_NAME_CustomerGroup
     , a.company_name
     , case
           when a.ACCOUNT_BOOK_TYPE = 'AR_CREDIT'
               then a.peoplesoft_ar_account_id
           when a.ACCOUNT_BOOK_TYPE = 'E_WALLET'
               then a.peoplesoft_ewallet_id
           else ''
    end                                                                 as people_soft_customer_id
     , a.ta_id                                                          as pams_customer_id
     , a.galaxy_customer_id
     
     , case
           when a.TRAN_TYPE in
                ('ONLINE_TOPUP', 'OFFLINE_TOPUP', 'OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
               then a.invoice_no
           when a.TRAN_TYPE = 'REFUND'
               then a.REFUND_RwsReferenceNo
           when a.TRAN_TYPE like '%COMMISSION%'
               then a.RwsReferenceNo
           else a.RwsReferenceNo
    end                                                                 as invoice_no
     , a.order_no                                                       as pams_order_no
     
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
           end                                                          as invoice_amount_exc_gst
     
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
           end                                                          as invoice_gst_amount
     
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
           end                                                          as invoice_amount_inc_gst
     
     
     , 'SGD'                                                            as currency
     , case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then a.external_order_no
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then a.reference_no
           else ''
    end                                                                 as ta_reference_no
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
           end                                                          as fixed_comm_exc_gst
     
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
           end                                                          as fixed_comm_inc_gst
     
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
           end                                                          as fixed_comm_gst_amount
     
     , case
           when a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP')
               then a.TOPUP_MPGS_ORDER_ID
           else a.MPGS_ORDER_ID
    end                                                                 as payment_reference_id
     , a.ta_id                                                          as main_ta_id
     , getdate()                                                        as create_time
     , getdate()                                                        as update_time
     , case
           when a.agent_commission_order_count = 0
               then 'discount'
           else 'commission'
    end                                                                 as commission_discounted_name
     , a.card_type                                                      as cc_type
     , case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.filename
           else ''
    end                                                                 as bci_pcc_no
     , case
           when a.TRAN_TYPE = 'ONLINE_TOPUP'
               then 'CreditCard'
           when a.payment_mode = 'eWallet'
               then 'Prepayment'
           else a.payment_mode
    end                                                                 as payment_mode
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
    end                                                                 as tax_invoice_or_credit_note_no
     , a.partnersInvoiceNo                                              as ccp
     
     , a.admin_fee_invoice_no                                           as Tax_Invoice_Number
     , a.Admin_Fee
     , a.Admin_Fee_before_GST
     , a.Admin_Fee_GST_Amount
     , g.relation_no
     , CASE
           WHEN SUBSTR(b.gst_rate, LENGTH(b.gst_rate), 1) != '%' THEN CONCAT(b.gst_rate, '%')
           ELSE b.gst_rate
    END                                                                 AS gst_rate
     
     , a.tran_type                                                      as sap_tran_type        
     , a.ACCOUNT_BOOK_TYPE                                              as sap_book_type        
     , a.STATUS_TIME                                                    as sap_status_time      
     , a.CREATE_TIME                                                    as sap_flow_create_time 
     , a.SOURCE_TRANSACTION_TIME                                        as sap_source_txn_time  
     , a.has_psft                                                                               
     , a.has_sap                                                                                
     , a.sap_ar_account_id                                                                      
     , a.sap_ewallet_id                                                                         
     , a.sap_commission_invoice_no                                                              
     , a.sap_fliptopup_invoice_no                                                               
from parms.silver_job_sit_fct_acct_book_flow_di a
         left join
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
      from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a) g
     on a.filename = g.filename
where (
    a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')
        
        or a.tran_type in ('ONLINE_TOPUP', 'OFFLINE_TOPUP', 'OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
    )
  and a.status = 'A'
  and (a.tran_type not in
       ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
    or (a.tran_type in
        ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
        
        and a.charge <> 0
           )
    ) )
select order_date_special_define
     , transaction_date
     , transaction_month
     , invoice_date
     , transaction_type
     , category
     , DICT_NAME_Category
     , customer_group
     , DICT_NAME_CustomerGroup
     , company_name
     , people_soft_customer_id
     , pams_customer_id
     , galaxy_customer_id
     , invoice_no
     , pams_order_no
     , invoice_amount_exc_gst
     , invoice_gst_amount
     , invoice_amount_inc_gst
     , currency
     , ta_reference_no
     , fixed_comm_exc_gst
     , fixed_comm_inc_gst
     , fixed_comm_gst_amount
     , payment_reference_id
     , main_ta_id
     , create_time
     , update_time
     , commission_discounted_name
     , cc_type
     , bci_pcc_no
     , payment_mode
     , account_book_flow_id
     , tax_invoice_or_credit_note_no
     , ccp
     , Tax_Invoice_Number
     , Admin_Fee
     , Admin_Fee_before_GST
     , Admin_Fee_GST_Amount
     , relation_no
     , gst_rate
     , 'PSFT'                                                           as source_system             
     , cast(null as string)                                             as sap_customer_id           
     , cast(null as string)                                             as sap_commission_invoice_no 
     , cast(null as string)                                             as fliptopup_invoice_no      
     
from dt_base
where has_psft = 'Y' 
union all



select distinct order_date_special_define
     , NULLIF(substr(sap_status_time, 1, 10), '')                       as transaction_date          
     , transaction_month
     , NULLIF(case
                  when sap_tran_type = 'OFFLINE_TOPUP'
                      then sap_source_txn_time
                  else sap_flow_create_time
                  end, '')                                              as invoice_date              
     , transaction_type
     , category
     , DICT_NAME_Category
     , customer_group
     , DICT_NAME_CustomerGroup
     , company_name
     , cast(null as string)                                             as people_soft_customer_id   
     , pams_customer_id
     , galaxy_customer_id
     , invoice_no
     , pams_order_no
     , invoice_amount_exc_gst
     , invoice_gst_amount
     , invoice_amount_inc_gst
     , currency
     , ta_reference_no
     , fixed_comm_exc_gst
     , fixed_comm_inc_gst
     , fixed_comm_gst_amount
     , payment_reference_id
     , main_ta_id
     , create_time
     , update_time
     , commission_discounted_name
     , cc_type
     , cast(null as string)                                             as bci_pcc_no                
     , payment_mode
     , account_book_flow_id
     , case
           when sap_tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                  'COMMISSION_KICK_BACK_REVERSAL')
               then cast(null as string)
           else tax_invoice_or_credit_note_no
    end                                                                 as tax_invoice_or_credit_note_no 
     , ccp
     , Tax_Invoice_Number
     , Admin_Fee
     , Admin_Fee_before_GST
     , Admin_Fee_GST_Amount
     , cast(null as string)                                             as relation_no               
     , gst_rate
     , 'SAP'                                                            as source_system             
     , case
           when sap_book_type = 'AR_CREDIT'
               then sap_ar_account_id
           when sap_book_type = 'E_WALLET'
               then sap_ewallet_id
    end                                                                 as sap_customer_id           
     , case
           when sap_tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
               then sap_commission_invoice_no
    end                                                                 as sap_commission_invoice_no 
     , case
           when sap_tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
               then sap_fliptopup_invoice_no
    end                                                                 as fliptopup_invoice_no      
     
from dt_base
where has_sap = 'Y'                                                                                 
  and sap_tran_type not in ('FLIPTOPUP_KICK_BACK', 'FLIPTOPUP_RETURN')                              
union all

select NULLIF(f1.trans_time, ''),
       NULLIF(transaction_date, ''),
       cast(transaction_month as string),
       NULLIF(invoice_date, ''),

       case
           when transaction_type = 'OFFLINE_E_WALLET_WITHDRAWAL'
               then 'OFFLINE_WITHDRAWAL'
           when transaction_type = 'ONLINE_E_WALLET_WITHDRAWAL'
               then 'ONLINE_WITHDRAWAL'
           else transaction_type end as transaction_type,
       category_type,
       category_name,
       customer_group,
       customer_group_name,
       customer_name,
       people_soft_customer_id,
       cast(pams_customer_id as bigint),
       galaxy_customer_id,
       invoice_no,
       pams_order_no,
       invoice_amount_exc_gst,
       gst_amount,
       invoice_amount_inc_gst,
       currency,
       ta_reference_no,
       fixed_comm_exc_gst,
       fixed_comm_inc_gst,
       fixed_comm_gst_amount,
       payment_reference_id,
       cast(main_ta_id as bigint),
       getdate()                     as create_time,
       getdate()                     as update_time,
       commission_discounted_name,
       cc_type,
       bci_pcc_no,

       case
           when payment_mode = 'eWallet'
               then 'Prepayment'
           else payment_mode end        payment_mode,
       account_book_flow_id,
       tax_invoice_or_credit_note_no,
       ccp,

       Tax_Invoice_Number,
       Admin_Fee,
       Admin_Fee_before_GST,
       Admin_Fee_GST_Amount,
       null                             relation_No,
       concat(b.gst_rate, '%')          gst_rate,
       'PSFT'                           source_system,             
       cast(null as string)             sap_customer_id,           
       cast(null as string)             sap_commission_invoice_no, 
       cast(null as string)             fliptopup_invoice_no
from parms.silver_job_sit_report_detail_transaction_support a
         left join
     (select order_No, max(gst_rate) gst_rate
      from parms.silver_job_sit_pams_agent_get_account_gst_rate_tmp
      group by order_No) b
     on a.pams_order_no = b.order_No
         left join (select distinct order_No, trans_time
                    from bme.bronze_raw_transaction_trans_order
                    ) f1
                   on a.pams_order_no = f1.order_No
;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_buyer_created_tax_invoice USING DELTA AS
select 'Fixed Commission'                                       as type
     , a.company_name                                           as customer_name
     , a.ta_id                                                  as pams_customer_id
     , case
           when a.account_book_type = 'AR_CREDIT'
               then a.peoplesoft_ar_account_id
           when a.account_book_type = 'E_WALLET'
               then a.peoplesoft_ewallet_id
    end                                                         as people_soft_customer_id
     , case
           when a.account_book_type = 'AR_CREDIT' and a.product_chanel = 'Galaxy'
               then a.galaxy_ar_credit
           when a.account_book_type = 'AR_CREDIT' and a.product_chanel = 'Vgs'
               then a.snapp_ar_credit
           when a.account_book_type = 'E_WALLET' and a.product_chanel = 'Galaxy'
               then a.galaxy_ewallet
           when a.account_book_type = 'E_WALLET' and a.product_chanel = 'Vgs'
               then a.snapp_ewallet
    end                                                         as galaxy_customer_id
     , NULLIF(a.invoice_date, '')                               as bci_tax_invoice_date
     , date_format(to_date(a.invoice_date, 'yyyy-MM-dd'), 'yyyyMM') as invoice_month
     , case
           when a.filename like 'PFC%'
               then a.filename
           else ''
    end                                                         as bci_tax_invoice_number
     , NULLIF(case
                  when a.filename like 'PCC%'
                      
                      then a.invoice_date
                  else ''
                  end, '')                                      as pcc_date
     , case
           when a.filename like 'PCC%'
               then a.filename
           else ''
    end                                                         as pcc_number
     , case
           when a.gst_reg_no is null or a.gst_reg_no = ''
               then 'N'
           else 'Y'
    end                                                         as gst_indicator
     , 'Standard Rate'                                          as gst_code
     , sum(case
               when a.tran_type in ('COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL') then -1 * a.bef_gst_amount
               when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED') then a.bef_gst_amount
               else 0
    end)                                                        as total_amount_exc_gst
     , sum(case
               when a.tran_type in ('COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL') then -1 * a.gst_amount
               when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED') then a.gst_amount
               else 0
    end)                                                        as total_gst_amount
     , sum(case
               when a.tran_type in ('COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
                   then -1 * a.charge 
               when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED')
                   then a.charge 
               else 0
    end)                                                        as total_amount_inc_amount
     , a.ta_id                                                  as main_ta_id
     , getdate()                                                as create_time
     , getdate()                                                as update_time
     , a.tax_invoice_or_credit_note_no
     , a.tax_invoice_or_credit_note_date
     , g.relation_no
     , concat(g.gst_rate, '%')                                     gst_rate
     , 'PSFT'                                                   as source_system          
     , cast(null as string)                                     as sap_customer_id        
     , cast(null as string)                                     as fliptopup_invoice_no   
     , cast(null as string)                                     as fliptopup_invoice_date 
     
from parms.silver_job_sit_fct_agent_buyer_created_tax_invoice_di a
         left join
     (select filename, relation_no, max(gst_rate) gst_rate
      from parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
      group by filename, relation_no) g
     on a.filename = g.filename
where a.TRAN_TYPE in
      ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
  and a.source_system = 'PSFT' 

group by a.company_name
       , a.ta_id
       , a.account_book_type
       , a.peoplesoft_ar_account_id
       , a.peoplesoft_ewallet_id
       , a.galaxy_ar_credit
       , a.galaxy_ewallet
       , a.invoice_date
       , a.filename
       , a.gst_reg_no
       , a.tax_invoice_or_credit_note_no
       , a.tax_invoice_or_credit_note_date
       , a.snapp_ar_credit
       , a.snapp_ewallet
       , a.product_chanel
       , g.relation_no
       , concat(g.gst_rate, '%')
union all



select 'Fixed Commission'                                       as type
     , a.company_name                                           as customer_name
     , a.ta_id                                                  as pams_customer_id
     , cast(null as string)                                     as people_soft_customer_id 
     , case
           when a.account_book_type = 'AR_CREDIT' and a.product_chanel = 'Galaxy'
               then a.galaxy_ar_credit
           when a.account_book_type = 'AR_CREDIT' and a.product_chanel = 'Vgs'
               then a.snapp_ar_credit
           when a.account_book_type = 'E_WALLET' and a.product_chanel = 'Galaxy'
               then a.galaxy_ewallet
           when a.account_book_type = 'E_WALLET' and a.product_chanel = 'Vgs'
               then a.snapp_ewallet
    end                                                         as galaxy_customer_id
     , NULLIF(a.invoice_date, '')                               as bci_tax_invoice_date
     , date_format(to_date(a.invoice_date, 'yyyy-MM-dd'), 'yyyyMM') as invoice_month
     , case
           when a.commission_invoice_no rlike '^(PFC|PFN)'
               then a.commission_invoice_no
           else ''
    end                                                         as bci_tax_invoice_number
     , NULLIF(case
                  when a.commission_invoice_no rlike '^(PCC|PCN)'
                      then a.invoice_date
                  else ''
                  end, '')                                      as pcc_date
     , case
           when a.commission_invoice_no rlike '^(PCC|PCN)'
               then a.commission_invoice_no
           else ''
    end                                                         as pcc_number
     , case
           when a.gst_reg_no is null or a.gst_reg_no = ''
               then 'N'
           else 'Y'
    end                                                         as gst_indicator
     , 'Standard Rate'                                          as gst_code
     , a.bef_gst_amount                                         as total_amount_exc_gst
     , a.gst_amount                                             as total_gst_amount
     , a.charge                                                 as total_amount_inc_amount
     , a.ta_id                                                  as main_ta_id
     , getdate()                                                as create_time
     , getdate()                                                as update_time
     , cast(null as string)                                     as tax_invoice_or_credit_note_no   
     , cast(null as string)                                     as tax_invoice_or_credit_note_date 
     , cast(null as string)                                     as relation_no                     
     , concat(regexp_replace(a.invoice_gst_rate, '%', ''), '%')  as gst_rate
     , 'SAP'                                                    as source_system
     , a.sap_customer_id                                                                           
     , a.fliptopup_invoice_no                                                                      
     , case
           when NULLIF(TRIM(a.fliptopup_invoice_no), '') is not null 
               then NULLIF(a.invoice_date, '')
    end                                                         as fliptopup_invoice_date
     
from parms.silver_job_sit_fct_agent_buyer_created_tax_invoice_di a
where a.source_system = 'SAP'
union all

select type,
       customer_name,
       cast(pams_customer_id as bigint),
       people_soft_customer_id,
       galaxy_customer_id,
       NULLIF(bci_tax_invoice_date, ''),
       bci_tax_invoice_month,
       bci_tax_invoice_number,
       NULLIF(pcc_date, '') as pcc_date,
       pcc_number,
       gst_indicator,
       gst_code,
       total_amount_exc_gst,
       total_gst_amount,
       total_amount_inc_amount,
       cast(main_ta_id as bigint)
        ,
       getdate()            as create_time
        ,
       getdate()            as update_time
        ,
       tax_invoice_or_credit_note_no
        ,
       tax_invoice_or_credit_note_date
        ,
       null                    relation_No
        ,
       concat(gst_rate, '%')
        ,
       'PSFT'               as source_system          
        ,
       cast(null as string) as sap_customer_id        
        ,
       cast(null as string) as fliptopup_invoice_no   
        ,
       cast(null as string) as fliptopup_invoice_date 
        
from parms.silver_job_sit_report_buyer_created_tax_invoice_support
;

INSERT INTO parms.gold_report_bmereport_report_detail_transaction
select '2021-11-19',
       '2021-11-22',
       '202111',
       '2021-11-22 16:22:39',
       'Fixed Commission Return',
       '10',
       'OTA–Commission',
       '1001',
       'Inbound',
       'Globaltix Pte Ltd',
       'WIN1300054',
       '33',
       '13701',
       '5495662',
       'BME211119001306',
       '0',
       '0',
       '0',
       'SGD',
       '211122162201213618006',
       '-110.4',
       '-118.08',
       '-7.68',
       null,
       '33',
       '2022-02-16 05:22:12',
       '2022-02-16 05:22:12',
       'commission',
       null,
       'PFCN0000000672',
       'eWallet',
       '213724',
       null,
       'CCP0000096291',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null, null;

INSERT INTO parms.gold_report_bmereport_report_detail_transaction
select '2021-11-19',
       '2022-02-22',
       '202202',
       '2022-02-22 16:22:39',
       'Fixed Commission Payout',
       '10',
       'OTA–Commission',
       '1001',
       'Inbound',
       'Globaltix Pte Ltd',
       'WIN1300054',
       '33',
       '13701',
       '5495662',
       'BME211119001306',
       '0',
       '0',
       '0',
       'SGD',
       '211122162201213618006',
       '110.4',
       '118.08',
       '7.68',
       null,
       '33',
       '2022-02-16 05:22:12',
       '2022-02-16 05:22:12',
       'commission',
       null,
       'PFC0000001447',
       'eWallet',
       '213724',
       null,
       'CCP0000096291',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null, null;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail USING DELTA AS
select '2021-11-19',
       '2021-11-22',
       '202111',
       'Globaltix Pte Ltd',
       '1001',
       'Inbound',
       '10',
       'OTA–Commission',
       'WIN1300054',
       '33',
       '13701',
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
       '2022-02-16 05-21-25',
       '2022-02-16 05-21-25',
       '-110.4',
       '-7.68',
       '-118.08',
       '105940.5',
       '2000',
       '106058.6',
       '213724',
       '',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null;

INSERT INTO parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail
select '2021-11-19',
       '2022-02-22',
       '202202',
       'Globaltix Pte Ltd',
       '1001',
       'Inbound',
       '10',
       'OTA–Commission',
       'WIN1300054',
       '33',
       '13701',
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
       '2022-02-16 05-21-25',
       '2022-02-16 05-21-25',
       '110.4',
       '7.68',
       '118.08',
       '105940.5',
       '2000',
       '106058.6',
       '213724',
       null,
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_detailed_transaction_report_spec_fix USING DELTA AS
select '2021-12-09',
       '2022-02-14',
       '202202',
       '2022-02-14 14:36:59',
       'Fixed Commission Payout',
       '20',
       'TA-Commission',
       '2001',
       'Inbound',
       '707-Inc Great Excursion Travel Pte Ltd',
       'WIN1300083',
       '1',
       '12528',
       '5571558',
       'BME211209002678',
       '0',
       '0',
       '0',
       'SGD',
       null,
       '25.23',
       '27',
       '1.77',
       null,
       '1',
       '2022-02-17 5:22:12',
       '2022-02-17 5:22:12',
       'commission',
       null,
       'PFC0000000802/PFC0000001363',
       'eWallet',
       '300671',
       null,
       'CCP0000150497',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null, null;

INSERT INTO parms.silver_job_sit_dws_detailed_transaction_report_spec_fix
select '2021-12-13',
       '2021-12-14',
       '202112',
       '2021-12-14 15:39:01',
       'Fixed Commission Return',
       '20',
       'TA-Commission',
       '2001',
       'Inbound',
       '707-Inc Great Excursion Travel Pte Ltd',
       'WIN1300083',
       '1',
       '12528',
       '5571558',
       'BME211213001530',
       '0',
       '0',
       '0',
       'SGD',
       null,
       '-25.23',
       '-27',
       '-1.77',
       null,
       '1',
       '2022-02-17 5:22:12',
       '2022-02-17 5:22:12',
       'commission',
       null,
       'PFCN0000000830/PFCN0000001364',
       'eWallet',
       '326678',
       null,
       'CCP0000150497',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null, null;

INSERT INTO parms.silver_job_sit_dws_detailed_transaction_report_spec_fix
select '2021-12-13',
       '2022-02-14',
       '202202',
       '2022-02-14 14:36:59',
       'Fixed Commission Payout',
       '20',
       'TA-Commission',
       '2001',
       'Inbound',
       '707-Inc Great Excursion Travel Pte Ltd',
       'WIN1300083',
       '1',
       '12528',
       '5588708',
       'BME211213000261',
       '0',
       '0',
       '0',
       'SGD',
       null,
       '16.82',
       '18',
       '1.18',
       null,
       '1',
       '2022-02-17 5:22:12',
       '2022-02-17 5:22:12',
       'commission',
       null,
       'PFC0000001363',
       'eWallet',
       '326870',
       null,
       'CCP0000163584',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null, null;

INSERT INTO parms.silver_job_sit_dws_detailed_transaction_report_spec_fix
select '2021-12-13',
       '2022-02-14',
       '202202',
       '2022-02-14 14:36:59',
       'Fixed Commission Payout',
       '20',
       'TA-Commission',
       '2001',
       'Inbound',
       '707-Inc Great Excursion Travel Pte Ltd',
       'WIN1300083',
       '1',
       '12528',
       '5588708',
       'BME211213000261',
       '0',
       '0',
       '0',
       'SGD',
       null,
       '16.82',
       '18',
       '1.18',
       null,
       '1',
       '2022-02-17 5:22:12',
       '2022-02-17 5:22:12',
       'commission',
       null,
       'PFC0000000829',
       'eWallet',
       '326870',
       null,
       'CCP0000163584',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null, null;

INSERT INTO parms.silver_job_sit_dws_detailed_transaction_report_spec_fix
select '2021-12-13',
       '2022-02-22',
       '202202',
       '2022-02-22 14:36:59',
       'Fixed Commission Return',
       '20',
       'TA-Commission',
       '2001',
       'Inbound',
       '707-Inc Great Excursion Travel Pte Ltd',
       'WIN1300083',
       '1',
       '12528',
       '5588708',
       'BME211213000261',
       '0',
       '0',
       '0',
       'SGD',
       null,
       '-16.82',
       '-18',
       '-1.18',
       null,
       '1',
       '2022-02-17 5:22:12',
       '2022-02-17 5:22:12',
       'commission',
       null,
       'PFCN0000001446',
       'eWallet',
       '326870',
       null,
       'CCP0000163584',
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null, null;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_detail_transaction USING DELTA AS
select `order_date_special_define`, `transaction_date`, `transaction_month`, `invoice_date`, `transaction_type`, `category_type`, `category_name`, `customer_group`, `customer_group_name`, `customer_name`, `people_soft_customer_id`, `pams_customer_id`, `galaxy_customer_id`, `invoice_no`, `pams_order_no`, `invoice_amount_exc_gst`, `gst_amount`, `invoice_amount_inc_gst`, `currency`, `ta_reference_no`, `fixed_comm_exc_gst`, `fixed_comm_inc_gst`, `fixed_comm_gst_amount`, `payment_reference_id`, `main_ta_id`, `create_time`, `update_time`, `commission_discounted_name`, `cc_type`, `bci_pcc_no`, `payment_mode`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `ccp`, `tax_invoice_number`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `sap_customer_id`, `sap_commission_invoice_no`, `fliptopup_invoice_no` from parms.gold_report_bmereport_report_detail_transaction
where (pams_order_No not in ('BME211209002678', 'BME211213001530', 'BME211213000261')
    or pams_order_No is null
    or coalesce(source_system, 'PSFT') <> 'PSFT') union all
select `order_date_special_define`, `transaction_date`, `transaction_month`, `invoice_date`, `transaction_type`, `category_type`, `category_name`, `customer_group`, `customer_group_name`, `customer_name`, `people_soft_customer_id`, `pams_customer_id`, `galaxy_customer_id`, `invoice_no`, `pams_order_no`, `invoice_amount_exc_gst`, `gst_amount`, `invoice_amount_inc_gst`, `currency`, `ta_reference_no`, `fixed_comm_exc_gst`, `fixed_comm_inc_gst`, `fixed_comm_gst_amount`, `payment_reference_id`, `main_ta_id`, `create_time`, `update_time`, `commission_discounted_name`, `cc_type`, `bci_pcc_no`, `payment_mode`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `ccp`, `tax_invoice_number`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `sap_customer_id`, `sap_commission_invoice_no`, `fliptopup_invoice_no` from parms.gold_report_bmereport_report_detail_transaction
where pams_order_No in ('BME211209002678', 'BME211213001530', 'BME211213000261')
  and transaction_type not in ('Fixed Commission Payout', 'Fixed Commission Return')
  and coalesce(source_system, 'PSFT') = 'PSFT' union all
select `order_date_special_define`, `transaction_date`, `transaction_month`, `invoice_date`, `transaction_type`, `category_type`, `category_name`, `customer_group`, `customer_group_name`, `customer_name`, `people_soft_customer_id`, `pams_customer_id`, `galaxy_customer_id`, `invoice_no`, `pams_order_no`, `invoice_amount_exc_gst`, `gst_amount`, `invoice_amount_inc_gst`, `currency`, `ta_reference_no`, `fixed_comm_exc_gst`, `fixed_comm_inc_gst`, `fixed_comm_gst_amount`, `payment_reference_id`, `main_ta_id`, `create_time`, `update_time`, `commission_discounted_name`, `cc_type`, `bci_pcc_no`, `payment_mode`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `ccp`, `tax_invoice_number`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `sap_customer_id`, `sap_commission_invoice_no`, `fliptopup_invoice_no` from parms.silver_job_sit_dws_detailed_transaction_report_spec_fix
;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_spec_fix USING DELTA AS
select '2021-12-09',
       '2022-02-14',
       '202202',
       '707-Inc Great Excursion Travel Pte Ltd',
       '2001',
       'Inbound',
       '20',
       'TA-Commission',
       'WIN1300083',
       '1',
       '12528',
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
       '2022-02-17 5:21:25',
       '2022-02-17 5:21:25',
       '25.23',
       '1.77',
       '27',
       '672936',
       '0',
       '672909',
       '300671',
       null,
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null;

INSERT INTO parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_spec_fix
select '2021-12-13',
       '2022-02-14',
       '202202',
       '707-Inc Great Excursion Travel Pte Ltd',
       '2001',
       'Inbound',
       '20',
       'TA-Commission',
       'WIN1300083',
       '1',
       '12528',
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
       '2022-02-17 5:21:25',
       '2022-02-17 5:21:25',
       '16.82',
       '1.18',
       '18',
       '658020',
       '0',
       '658002',
       '326870',
       null,
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null;

INSERT INTO parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_spec_fix
select '2021-12-13',
       '2021-12-14',
       '202112',
       '707-Inc Great Excursion Travel Pte Ltd',
       '2001',
       'Inbound',
       '20',
       'TA-Commission',
       'WIN1300083',
       '1',
       '12528',
       'Fixed Commission Return',
       '2021-12-14 15:39:01',
       'PFCN0000000830/PFCN0000001364',
       'BME211213001530',
       '5571558',
       '0',
       '0',
       '0',
       null,
       '1',
       '2022-02-17 5:21:25',
       '2022-02-17 5:21:25',
       '-25.23',
       '-1.77',
       '-27',
       '658191',
       '0',
       '658218',
       '326678',
       null,
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null;

INSERT INTO parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_spec_fix
select '2021-12-13',
       '2022-02-14',
       '202202',
       '707-Inc Great Excursion Travel Pte Ltd',
       '2001',
       'Inbound',
       '20',
       'TA-Commission',
       'WIN1300083',
       '1',
       '12528',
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
       '2022-02-17 5:21:25',
       '2022-02-17 5:21:25',
       '16.82',
       '1.18',
       '18',
       '658020',
       '0',
       '658002',
       '326870',
       null,
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null;

INSERT INTO parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_spec_fix
select '2021-12-13',
       '2022-02-22',
       '202202',
       '707-Inc Great Excursion Travel Pte Ltd',
       '2001',
       'Inbound',
       '20',
       'TA-Commission',
       'WIN1300083',
       '1',
       '12528',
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
       '2022-02-17 5:21:25',
       '2022-02-17 5:21:25',
       '-16.82',
       '-1.18',
       '-18',
       '658020',
       '0',
       '658002',
       '326870',
       null,
       null,
       null,
       null,
       null,
       null relation_No,
       '7%' gst_rate,
       'PSFT', null, null;

CREATE OR REPLACE TABLE parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail USING DELTA AS
select `order_date_special_define`, `transaction_date`, `transaction_month`, `customer_name`, `customer_group`, `customer_group_name`, `category_type`, `category_name`, `people_soft_customer_id`, `pams_customer_id`, `galaxy_customer_id`, `transaction_type`, `invoice_date`, `invoice_number`, `pams_order_no`, `galaxy_order_no`, `invoice_amount_exc_gst`, `invoice_gst_amount`, `invoice_amount_inc_gst`, `ta_reference_no`, `main_ta_id`, `create_time`, `update_time`, `commission_amount_exc_gst`, `commission_gst_amount`, `commission_amount_inc_gst`, `closing_balance`, `threshold`, `opening_balance`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `tax_invoice_number`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `sap_customer_id`, `fliptopup_invoice_no` from parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail
where (pams_order_No not in ('BME211209002678', 'BME211213001530', 'BME211213000261')
    or pams_order_No is null
    or coalesce(source_system, 'PSFT') <> 'PSFT') union all
select `order_date_special_define`, `transaction_date`, `transaction_month`, `customer_name`, `customer_group`, `customer_group_name`, `category_type`, `category_name`, `people_soft_customer_id`, `pams_customer_id`, `galaxy_customer_id`, `transaction_type`, `invoice_date`, `invoice_number`, `pams_order_no`, `galaxy_order_no`, `invoice_amount_exc_gst`, `invoice_gst_amount`, `invoice_amount_inc_gst`, `ta_reference_no`, `main_ta_id`, `create_time`, `update_time`, `commission_amount_exc_gst`, `commission_gst_amount`, `commission_amount_inc_gst`, `closing_balance`, `threshold`, `opening_balance`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `tax_invoice_number`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `sap_customer_id`, `fliptopup_invoice_no` from parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail
where pams_order_No in ('BME211209002678', 'BME211213001530', 'BME211213000261')
  and transaction_type not in ('Fixed Commission Payout', 'Fixed Commission Return')
  and coalesce(source_system, 'PSFT') = 'PSFT' union all
select `order_date_special_define`, `transaction_date`, `transaction_month`, `customer_name`, `customer_group`, `customer_group_name`, `category_type`, `category_name`, `people_soft_customer_id`, `pams_customer_id`, `galaxy_customer_id`, `transaction_type`, `invoice_date`, `invoice_number`, `pams_order_no`, `galaxy_order_no`, `invoice_amount_exc_gst`, `invoice_gst_amount`, `invoice_amount_inc_gst`, `ta_reference_no`, `main_ta_id`, `create_time`, `update_time`, `commission_amount_exc_gst`, `commission_gst_amount`, `commission_amount_inc_gst`, `closing_balance`, `threshold`, `opening_balance`, `account_book_flow_id`, `tax_invoice_or_credit_note_no`, `tax_invoice_number`, `admin_fee`, `admin_fee_before_gst`, `admin_fee_gst_amount`, `relation_no`, `gst_rate`, `source_system`, `sap_customer_id`, `fliptopup_invoice_no` from parms.silver_job_sit_dws_ta_account_balance_detail_report_for_ewallet_spec_fix
;
