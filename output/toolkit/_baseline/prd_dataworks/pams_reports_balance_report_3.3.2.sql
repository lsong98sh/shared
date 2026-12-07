--*****************************************
-- pams_reports_balance_report_3.3.2
-- report 9, 10, 14

--upd 2020-12-18 可能由于dataphin版本变更，代码文件突然不能保存和执行，所以将3.3 拆分成3.3.1和3.3.2
--upd 2021-10-27 -- 拆分withdrawalI 与 admin_fee 原来是一条长记录，拆分成两条
--*****************************************

--report 9
insert
overwrite table rws_pams_report_prd.dws_Tax_Invoice_Listing_Report partition (ds)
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
     --,'Standard Rate' as gst_code
     , cast(round(cast(b.gst_rate as double)) as int) || '%'            as gst_code
     --,a.fee_net_amount - a.tax_amount as invoice_amount_exc_gst
     , a.BEF_GST_AMOUNT                                                 as invoice_amount_exc_gst
     --,a.tax_amount as invoice_gst_amount
     , a.GST_AMOUNT                                                     as invoice_gst_amount
     --,a.fee_net_amount as invoice_amount_inc_gst
     , a.CHARGE                                                         as invoice_amount_inc_gst
     , NULLIF(case
                  when a.TRAN_TYPE in
                       ('ONLINE_TOPUP', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                        'COMMISSION_KICK_BACK_REVERSAL')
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
    -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.bef_gst_amount
           else 0
           end                                                          as incentive_amount_exc_gst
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
    -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.gst_amount
           else 0
           end                                                          as incentive_gst_amount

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
    -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.charge
           else 0
           end                                                          as incentive_amount_inc_gst
     , a.account_book_flow_id
     --,${bizdate}
     --2021-09-16 Admin fee新需求
     --2021-10-27 拆分withdrawalI 与 admin_fee 原来是一条长记录，拆分成两条,所以Admin_Fee,Admin_Fee_before_GST,           --Admin_Fee_GST_Amount 为空
     , a.admin_fee_invoice_no                                           as Tax_Invoice_Number
     , null                                                                Admin_Fee
     , null                                                                Admin_Fee_before_GST
     , null                                                                Admin_Fee_GST_Amount
     , '100031'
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

-- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
where a.TRAN_TYPE in ('ONLINE_TOPUP', 'OFFLINE_TOPUP', 'OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
  and a.CHARGE <> 0
  and a.BEF_GST_AMOUNT <> 0
  and a.status = 'A'
--and     a.ds >= '20100101'
--and     a.ds <= '20290909'
  and a.ds = '100031'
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
     --,'Standard Rate' as gst_code
     , cast(round(cast(b.gst_rate as double)) as int) || '%'            as gst_code
     --,a.fee_net_amount - a.tax_amount as invoice_amount_exc_gst
     , a.Admin_Fee_before_GST                                           as invoice_amount_exc_gst
     --,a.tax_amount as invoice_gst_amount
     , a.Admin_Fee_GST_Amount                                           as invoice_gst_amount
     --,a.fee_net_amount as invoice_amount_inc_gst
     , a.Admin_Fee                                                      as invoice_amount_inc_gst
     , NULLIF(case
                  when a.TRAN_TYPE in
                       ('ONLINE_TOPUP', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                        'COMMISSION_KICK_BACK_REVERSAL')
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
    -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.bef_gst_amount
           else 0
           end                                                          as incentive_amount_exc_gst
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
    -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.gst_amount
           else 0
           end                                                          as incentive_gst_amount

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
    -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then a.charge
           else 0
           end                                                          as incentive_amount_inc_gst
     , a.account_book_flow_id
     --,${bizdate}
     --2021-09-16 Admin fee新需求
     --2021-10-27 拆分withdrawalI 与 admin_fee 原来是一条长记录，拆分成两条,所以Admin_Fee,Admin_Fee_before_GST,           --Admin_Fee_GST_Amount 为空
     , a.admin_fee_invoice_no                                           as Tax_Invoice_Number
     , null                                                                Admin_Fee
     , null                                                                Admin_Fee_before_GST
     , null                                                                Admin_Fee_GST_Amount
     , '100031'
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

         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f1
                   on a.order_No = f1.order_No
-- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
where a.TRAN_TYPE in ('OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
  and a.admin_fee is not null -- 拆分withdrawalI 与 admin_fee 原来是一条长记录，拆分成两条
  and a.CHARGE <> 0
  and a.status = 'A'
  and a.ds = '100031'
  and a.tran_type not in
      ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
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
--2021-09-16 Admin fee新需求
       Tax_Invoice_Number,
       Admin_Fee,
       Admin_Fee_before_GST,
       Admin_Fee_GST_Amount,
       ds
from rws_pams_report_prd.report_tax_invoice_support
where ds = '100031';


--report 10
insert
overwrite table rws_pams_report_prd.dws_Detailed_Transaction_Report partition (ds)
select NULLIF(f1.trans_time, '')
     , NULLIF(case
                  when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
                      then nvl(a.redressBCInPCC, substr(a.STATUS_TIME, 1, 10))
                  else substr(a.STATUS_TIME, 1, 10)
                  end, '')                                              as transaction_date
     , to_char(to_date(a.STATUS_TIME, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm') as transaction_month
     , NULLIF(case
                  when a.TRAN_TYPE = 'OFFLINE_TOPUP'
                      then a.SOURCE_TRANSACTION_TIME
                  when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_RETURN')
                      then nvl(a.redressBCInPCC, a.CREATE_TIME)
                  else a.CREATE_TIME
                  end, '')                                              as invoice_date
     --,a.TRAN_TYPE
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
     -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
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
    --  case when a.TRAN_TYPE in ('ONLINE_TOPUP','OFFLINE_TOPUP')
    --         then a.BEF_GST_AMOUNT
    --       else (a.fee_net_amount - a.tax_amount)
    --       end as invoice_amount_exc_gst
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then 0
           else a.BEF_GST_AMOUNT
           end                                                          as invoice_amount_exc_gst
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
    --  case when a.TRAN_TYPE in ('ONLINE_TOPUP','OFFLINE_TOPUP')
    --         then a.GST_AMOUNT
    --       else a.tax_amount
    --       end as invoice_gst_amount
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then 0
           else a.GST_AMOUNT
           end                                                          as invoice_gst_amount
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
    --  case when a.TRAN_TYPE in ('ONLINE_TOPUP','OFFLINE_TOPUP')
    --         then a.CHARGE
    --       else a.fee_net_amount
    --       end as invoice_amount_inc_gst
       case
           when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'COMMISSION_KICK_BACK_REVERSAL')
               then 0
           else a.CHARGE
           end                                                          as invoice_amount_inc_gst
     --,a.currency
     -- 2020-11-27, requested by juewei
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
     -- a.commission_fee_amount as fixed_comm_exc_gst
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
     -- (a.commission_fee_amount + a.commission_tax_amount) as fixed_comm_inc_gst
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
     -- a.commission_tax_amount as fixed_comm_gst_amount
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
               and a.invoice_no is not null and length(a.invoice_no) > 0 --取admin_fee_invoice_no 与invoice_no 联起来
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
     --2021-09-16 Admin fee新需求
     , a.admin_fee_invoice_no                                           as Tax_Invoice_Number
     , a.Admin_Fee
     , a.Admin_Fee_before_GST
     , a.Admin_Fee_GST_Amount
     , g.relation_no
     , CASE
           WHEN SUBSTR(b.gst_rate, LENGTH(b.gst_rate), 1) != '%' THEN CONCAT(b.gst_rate, '%')
           ELSE b.gst_rate
    END                                                                 AS gst_rate
     , '100031'
from rws_pams_report_prd.fct_acct_book_flow_di a
         left join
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
      from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a) g
     on a.filename = g.filename
where (
    a.trans_status in ('Confirmed', 'Complete', 'ArchiveFailed')
        -- 20210903 新增交易类型，提款 OFFLINE_E_WALLET_WITHDRAWAL，为负值
        or a.tran_type in ('ONLINE_TOPUP', 'OFFLINE_TOPUP', 'OFFLINE_E_WALLET_WITHDRAWAL', 'ONLINE_E_WALLET_WITHDRAWAL')
    )
  and a.status = 'A'
  and (a.tran_type not in
       ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
    or (a.tran_type in
        ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
        --and a.commission_flag = 'Y'
        and a.charge <> 0
           )
    )
  and a.ds = '100031'
--and     a.tran_type not in ('COMMISSION_KICK_BACK','COMMISSION_KICK_BACK_REDRESSED')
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
--2021-09-16 Admin fee新需求
       Tax_Invoice_Number,
       Admin_Fee,
       Admin_Fee_before_GST,
       Admin_Fee_GST_Amount,
       null                             relation_No,
       concat(b.gst_rate, '%')          gst_rate,
       a.ds
from rws_pams_report_prd.report_detail_transaction_support a
         left join
     (select order_No, max(gst_rate) gst_rate, ds
      from rws_pams_report_prd.pams_agent_get_account_gst_rate_tmp
      group by order_No, ds) b
     on a.pams_order_no = b.order_No
         left join (select distinct order_No, trans_time
                    from rws_pams_report_prd.dtp_pams_trans_trans_order
                    where ds = '100031') f1
                   on a.pams_order_no = f1.order_No
where a.ds = '100031';
--and     a.ds >= '20100101'
--and     a.ds <= '20290909'

--select * from rws_pams_report_prd.dws_TA_account_balance_summary_report_for_ARaccount where ds = 20200606 and customer_group_name is not null;
--select * from rws_pams_report_prd.dws_Tax_Invoice_Listing_Report where ds <> -1 and category_name is not null;
--select distinct ACCOUNT_BOOK_TYPE from rws_pams_report_prd.fct_acct_book_flow_di where ds <> -1


--select * from rws_pams_report_prd.fct_agent_buyer_created_tax_invoice_di a where ds = '100031' --and invoice_date = '2020-05-10'
--and a.TRAN_TYPE in ('COMMISSION_KICK_BACK','COMMISSION_KICK_BACK_REDRESSED','COMMISSION_RETURN','COMMISSION_KICK_BACK_REVERSAL')
--and     a.ds = '100031' and filename = 'PFC0000000098'
--select * from rws_pams_report_prd.dws_Buyer_Created_Tax_Invoice_Listing_Report where ds = '100031' and pcc_number = 'PFC0000000098'

--report 14
insert
overwrite table rws_pams_report_prd.dws_Buyer_Created_Tax_Invoice_Listing_Report partition (ds)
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
     , to_char(to_date(a.invoice_date, 'yyyy-mm-dd'), 'yyyymm') as invoice_month
     , case
           when a.filename like 'PFC%'
               then a.filename
           else ''
    end                                                         as bci_tax_invoice_number
     , NULLIF(case
                  when a.filename like 'PCC%'
                      --then to_char(to_date(a.invoice_date,'yyyy-mm-dd'),'yyyymm')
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
                   then -1 * a.charge --(a.bef_gst_amount + a.gst_amount)
               when a.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED')
                   then a.charge --a.bef_gst_amount + a.gst_amount
               else 0
    end)                                                        as total_amount_inc_amount
     , a.ta_id                                                  as main_ta_id
     , getdate()                                                as create_time
     , getdate()                                                as update_time
     , a.tax_invoice_or_credit_note_no
     , a.tax_invoice_or_credit_note_date
     , g.relation_no
     , concat(g.gst_rate, '%')                                     gst_rate
     , '100031'
from rws_pams_report_prd.fct_agent_buyer_created_tax_invoice_di a
         left join
     (select filename, relation_no, max(gst_rate) gst_rate
      from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice_merge a
      group by filename, relation_no) g
     on a.filename = g.filename
where a.TRAN_TYPE in
      ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN', 'COMMISSION_KICK_BACK_REVERSAL')
  and a.ds = '100031'
--and     to_char(to_date(a.invoice_date,'yyyy-mm-dd'),'yyyymmdd') <= ${bizdate}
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
       ds
from rws_pams_report_prd.report_Buyer_Created_Tax_Invoice_support
where ds = '100031';

--fixing sepcial order for the pams issue data on 22 Feb
--set transaction_date is 22 Feb
insert into rws_pams_report_prd.dws_Detailed_Transaction_Report partition(ds)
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
       '100031';
--need to adjust the PFCN to NEW ONE
insert into rws_pams_report_prd.dws_Detailed_Transaction_Report partition(ds)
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
       '100031';


--rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet
insert into rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet partition(ds)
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
       '100031';
--need to adjust the PFCN to NEW ONE
insert into rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet partition(ds)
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
       '100031';


--lili  --------
drop table if EXISTS rws_pams_report_prd.dws_Detailed_Transaction_Report_spec_fix;
create table if not EXISTS rws_pams_report_prd.dws_Detailed_Transaction_Report_spec_fix like rws_pams_report_prd.dws_Detailed_Transaction_Report;

insert into rws_pams_report_prd.dws_Detailed_Transaction_Report_spec_fix partition(ds)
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
       '100031';

insert into rws_pams_report_prd.dws_Detailed_Transaction_Report_spec_fix partition(ds)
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
       '100031';

insert into rws_pams_report_prd.dws_Detailed_Transaction_Report_spec_fix partition(ds)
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
       '100031';

insert into rws_pams_report_prd.dws_Detailed_Transaction_Report_spec_fix partition(ds)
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
       '100031';

--need to adjust the PFCN to NEW ONE
insert into rws_pams_report_prd.dws_Detailed_Transaction_Report_spec_fix partition(ds)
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
       '100031';


insert
overwrite table rws_pams_report_prd.dws_Detailed_Transaction_Report partition(ds)
select *
from rws_pams_report_prd.dws_Detailed_Transaction_Report
where (pams_order_No not in ('BME211209002678', 'BME211213001530', 'BME211213000261')
    or pams_order_No is null)
  and ds <> -1
union all
select *
from rws_pams_report_prd.dws_Detailed_Transaction_Report
where pams_order_No in ('BME211209002678', 'BME211213001530', 'BME211213000261')
  and transaction_type not in ('Fixed Commission Payout', 'Fixed Commission Return')
  and ds <> -1
union all
select *
from rws_pams_report_prd.dws_Detailed_Transaction_Report_spec_fix
where ds <> -1;


drop table if exists rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet_spec_fix;
create table if not EXISTS rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet_spec_fix like rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet;

insert into rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet_spec_fix partition(ds)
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
       '100031';


insert into rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet_spec_fix partition(ds)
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
       '100031';

insert into rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet_spec_fix partition(ds)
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
       '100031';

insert into rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet_spec_fix partition(ds)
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
       '100031';


--need to adjust the PFCN to NEW ONE
insert into rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet_spec_fix partition(ds)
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
       '100031';



insert
overwrite table rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet partition(ds)
select *
from rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet
where (pams_order_No not in ('BME211209002678', 'BME211213001530', 'BME211213000261')
    or pams_order_No is null)
  and ds <> -1
union all
select *
from rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet
where pams_order_No in ('BME211209002678', 'BME211213001530', 'BME211213000261')
  and transaction_type not in ('Fixed Commission Payout', 'Fixed Commission Return')
  and ds <> -1
union all
select *
from rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet_spec_fix
where ds <> -1;

