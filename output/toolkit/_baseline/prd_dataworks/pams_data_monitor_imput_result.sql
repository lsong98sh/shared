insert
overwrite table dws_pams_data_monitor_imput_result partition(ds)
select getdate(),
       ${bizdate}                                                           data_time,
       1,
       case
           when sum(trunc(run_result)) / max(trunc(run_result)) - count(1) = 0
               then 'the pams data & report data & pfc data is correct'
           else 'the pams data & report data & pfc data is not balance' end issue_description,
       case
           when sum(trunc(run_result)) / max(trunc(run_result)) - count(1) = 0
               then 'OK'
           else 'ERROR' end                                                 status,
       ${bizdate}
from rws_pams_report_prd.dws_pams_data_monitor_collect_data
where replace(data_time, '-', '') = ${bizdate}
  and table_name in ('dws_Fixed_Commission_Report_rws', 'dws_ta_account_balance_detail_report_for_ewallet',
                     'report_fixed_commission_pams_bkp', 'dws_buyer_created_tax_invoice_listing_report',
                     'dws_detailed_transaction_report', 'dtp_pams_agent_account_book_flow')
  and ds <> -1;

--for the dws_buyer_created_tax_invoice_listing_report data is one day later than others
insert into table dws_pams_data_monitor_imput_result partition(ds)
select getdate(),
       ${bizdate}                                                                                                            data_time,
       1,
       case
           when sum(trunc(run_result)) / max(trunc(run_result)) - count(1) = 0
               then 'the dws_buyer_created_tax_invoice_listing_report is the same as the pams data & report data & pfc data'
           else 'the dws_buyer_created_tax_invoice_listing_report is not balance the pams data & report data & pfc data' end issue_description,
       case
           when sum(trunc(run_result)) / max(trunc(run_result)) - count(1) = 0
               then 'OK'
           else 'ERROR' end                                                                                                  status,
       ${bizdate}
from rws_pams_report_prd.dws_pams_data_monitor_collect_data
where replace(data_time, '-', '') = to_char(dateadd(to_date(${bizdate}, 'yyyymmdd'), -1, 'dd'), 'yyyymmdd')
  and table_name in ('dws_Fixed_Commission_Report_rws', 'dws_ta_account_balance_detail_report_for_ewallet',
                     'report_fixed_commission_pams_bkp', 'dws_buyer_created_tax_invoice_listing_report',
                     'dws_detailed_transaction_report', 'dtp_pams_agent_account_book_flow')
  and ds <> -1;


insert into rws_pams_report_prd.dws_pams_data_monitor_imput_result partition(ds)
select getdate(),
       concat_ws('-', to_char(dateadd(to_date(${bizdate}, 'yyyymmdd'), -1, 'dd'), 'yyyymmdd'), ${bizdate}) data_time,
       2,
       case
           when run_result > 3 then 'Missing API DATA at PSFT'
           else 'API DATA PSFT IS OK'
           end                                                                                             issue_description,
       case
           when run_result > 3 then 'ERROR'
           else 'OK'
           end                                                                                             status,
       ${bizdate}                                                                                          ds
from rws_pams_report_prd.dws_pams_data_monitor_collect_data
where ds = ${bizdate}
  and table_name = 'missing_api_psft';