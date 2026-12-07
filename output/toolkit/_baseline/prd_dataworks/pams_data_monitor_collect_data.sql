-- clean up partition ds < bizdate -365

ALTER TABLE rws_pams_report_prd.report_fixed_commission_pams_bkp DROP IF EXISTS PARTITION (ds < replace(cast(DATE_SUB(to_date('${bizdate}', 'yyyyMMdd'), 365) as string), '-', ''));


insert
overwrite table rws_pams_report_prd.dws_pams_data_monitor_collect_data partition(ds)
select getdate()                                          run_sql_time,
       transaction_date,
       'dws_ta_account_balance_detail_report_for_ewallet' table_name,
       sum(abs(commission_amount_inc_gst))                commission_amount_inc_gst,
       ${bizdate}
from rws_pams_report_prd.dws_ta_account_balance_detail_report_for_ewallet
where replace(substr(transaction_date, 1, 10), '-', '') = ${bizdate}
  and ds = 100031
group by getdate(),
         transaction_date
union all
select getdate(),
       transaction_date,
       'dws_detailed_transaction_report' table_name,
       sum(abs(fixed_comm_inc_gst))      commission_amount_inc_gst,
       ${bizdate}
from rws_pams_report_prd.dws_detailed_transaction_report
where replace(substr(transaction_date, 1, 10), '-', '') = ${bizdate}
  and ds = 100031
group by getdate(),
         transaction_date
union all
select getdate(),
       substr(transaction_date, 1, 10),
       'report_fixed_commission_pams_bkp'  table_name,
       sum(abs(commission_amount_inc_gst)) commission_amount_inc_gst,
       ${bizdate}
from rws_pams_report_prd.report_fixed_commission_pams_bkp
where (length(pcc_no) > 0 or length(bci_No) > 0)
  and replace(substr(transaction_date, 1, 10), '-', '') = ${bizdate}
  and ds = ${bizdate}
group by getdate(),
         substr(transaction_date, 1, 10)
union all
select getdate(),
       substr(transaction_date, 1, 10),
       'dws_Fixed_Commission_Report_rws'   table_name,
       sum(abs(commission_amount_inc_gst)) commission_amount_inc_gst,
       ${bizdate}
from rws_pams_report_prd.dws_Fixed_Commission_Report_rws
where replace(substr(transaction_date, 1, 10), '-', '') = ${bizdate}
  and ds = 100031
group by getdate(),
         substr(transaction_date, 1, 10)
union all
select getdate(),
       substr(status_time, 1, 10),
       'dtp_pams_agent_account_book_flow' table_name,
       sum(abs(charge))                   commission_amount_inc_gst,
       ${bizdate}
from rws_pams_report_prd.dtp_pams_agent_account_book_flow
where tran_type in
      ('COMMISSION_RETURN', 'COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REVERSAL', 'COMMISSION_KICK_BACK_REDRESSED')
  and replace(substr(status_time, 1, 10), '-', '') = ${bizdate}
  and ds = 100031
group by getdate(),
         substr(status_time, 1, 10)
union all
select getdate(),
       to_char(dateadd(to_date(bci_tax_invoice_date, 'yyyy-mm-dd'), -1, 'dd'), 'yyyy-mm-dd'),
       'dws_buyer_created_tax_invoice_listing_report' table_name,
       sum(abs(total_amount_inc_amount))              commission_amount_inc_gst,
       ${bizdate}
from rws_pams_report_prd.dws_buyer_created_tax_invoice_listing_report
where replace(substr(bci_tax_invoice_date, 1, 10), '-', '') = ${bizdate}
  and ds = 100031
group by getdate(),
         to_char(dateadd(to_date(bci_tax_invoice_date, 'yyyy-mm-dd'), -1, 'dd'), 'yyyy-mm-dd');



drop table if exists rws_pams_report_prd.jfh_tmp_pams_missing_api_11;

create table if not exists rws_pams_report_prd.jfh_tmp_pams_missing_api_11 as
SELECT aa1.REFERENCE_NO
     , aa1.max_node_step
     , aa1.create_time
     , aa1.tran_type booking_type
     , aa1.booking_charge
     , aa1.commission_back_charge
     , bb1.tran_type refund_type
     , bb1.charge    refund_charge
FROM (SELECT a3.REFERENCE_NO
           , a3.create_time
           , a3.REFERENCE_NO_commission_back
           , a3.tran_type
           , a3.booking_charge
           , a3.commission_back_charge
           , a4.max_node_step
      FROM (SELECT *
            FROM (SELECT a1.REFERENCE_NO
                       , a1.tran_type
                       , a1.create_time
                       , a1.charge       booking_charge
                       , a2.REFERENCE_NO REFERENCE_NO_commission_back
                       , a2.charge       commission_back_charge

                  FROM (SELECT *
                        FROM rws_pams_report_prd.dtp_pams_agent_account_book_flow
                        WHERE tran_type = 'BOOKING_ORDER'
                          AND source_transaction_id IS NULL
                          AND ACCOUNT_BOOK_TYPE IN ('E_WALLET', 'AR_CREDIT', 'CREDIT_CARD')
                          AND ds <> -1
                          AND create_time >=
                              to_char(dateadd(to_date(${bizdate}, 'yyyymmdd'), -1, 'dd'), 'yyyy-mm-dd hh:mi:ss')
                          AND create_time <
                              to_char(dateadd(to_date(${bizdate}, 'yyyymmdd'), 1, 'dd'), 'yyyy-mm-dd hh:mi:ss')
                           --and     REFERENCE_NO  in ('BME220502001835','BME220520000637')
                       ) a1
                           LEFT join (SELECT *
                                      FROM rws_pams_report_prd.dtp_pams_agent_account_book_flow
                                      WHERE tran_type = 'COMMISSION_KICK_BACK'
                                        AND ds <> -1
                                        AND create_time >=
                                            to_char(dateadd(to_date(${bizdate}, 'yyyymmdd'), -2, 'dd'),
                                                    'yyyy-mm-dd hh:mi:ss')
                                        AND create_time <
                                            to_char(dateadd(to_date(${bizdate}, 'yyyymmdd'), 1, 'dd'),
                                                    'yyyy-mm-dd hh:mi:ss')) a2
                                     ON a1.REFERENCE_NO = a2.REFERENCE_NO) b1) a3
               LEFT JOIN
           (select max(node_step) max_node_step, order_No
            from rws_pams_report_prd.dtp_pams_trans_trans_template_instance
            where ds <> -1
            group by order_No) a4
           ON a3.REFERENCE_NO = a4.order_No) aa1
         left join
     (SELECT REFERENCE_NO, tran_type, charge
      FROM rws_pams_report_prd.dtp_pams_agent_account_book_flow
      WHERE tran_type = 'REFUND'
        AND ds <> -1
        AND create_time >=
            to_char(dateadd(to_date(${bizdate}, 'yyyymmdd'), -2, 'dd'), 'yyyy-mm-dd hh:mi:ss')
        AND create_time <
            to_char(dateadd(to_date(${bizdate}, 'yyyymmdd'), 1, 'dd'), 'yyyy-mm-dd hh:mi:ss')) bb1
     ON aa1.REFERENCE_NO = bb1.REFERENCE_NO;


drop table if exists rws_pams_report_prd.jfh_tmp_pams_missing_api_2;

create table if not exists rws_pams_report_prd.jfh_tmp_pams_missing_api_2 as
select *
from rws_pams_report_prd.jfh_tmp_pams_missing_api_11
where max_node_step > 1000
  and (length(refund_type) = 0 or refund_type is null)
  and commission_back_charge > 0;


insert into rws_pams_report_prd.dws_pams_data_monitor_collect_data partition(ds)
select run_sql_time, transaction_date, issue_description, sum(v_count) v_count, ds
from (select getdate()                    run_sql_time,
             substr(create_time, 1, 10)   transaction_date,
             'missing_api_psft'           issue_description,
             count(distinct reference_no) v_count,
             ${bizdate}                   ds
      from rws_pams_report_prd.jfh_tmp_pams_missing_api_2
      group by substr(create_time, 1, 10)
      union all
      select getdate()                                              run_sql_time,
             to_char(to_date(${bizdate}, 'yyyymmdd'), 'yyyy-mm-dd') transaction_date,
             'missing_api_psft'                                     issue_description,
             0                                                      v_count,
             ${bizdate}                                             ds) a1
group by run_sql_time, transaction_date, issue_description, ds
