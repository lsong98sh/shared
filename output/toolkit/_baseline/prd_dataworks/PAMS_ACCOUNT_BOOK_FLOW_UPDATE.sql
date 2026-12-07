--MaxCompute_SQL
--********************************************************************--
--所属主题: 数据属于哪个数据域或业务场景下---如交易域、运营数据报表
--功能描述: 数据记录的描述，如数据是什么、统计粒度等
--创建者: Dataphin Super Admin(PRDTPAPPADM1@rws)
--创建日期: 2022-05-03 21:58:03
--修改日期	修改人	修改内容
--yyyymmdd	name	comment
--********************************************************************--
--MaxCompute_SQL
--********************************************************************--
--所属主题: 数据属于哪个数据域或业务场景下---如交易域、运营数据报表
--功能描述: 数据记录的描述，如数据是什么、统计粒度等
--创建者: Dataphin Super Admin(PRDTPAPPADM1@rws)
--创建日期: 2022-05-03 21:58:03
--修改日期	修改人	修改内容
--yyyymmdd	name	comment
--********************************************************************--

--drop table if exists rws_pams_report_prd.dws_pams_update_transaction_date_for_regeneration_pfc_pcc;
--create table  rws_pams_report_prd.dws_pams_update_transaction_date_for_regeneration_pfc_pcc as
--select distinct pams_booking_id,customer_name,'2022-09-21 14:00:00' re_generate_transaction_date
--from rws_pams_report_prd.dws_fixed_commission_report_rws  where
--substr(transaction_date,1,10) in ('2022-05-07','2022-06-15')
--and  length(bci_No) =0 and length(pcc_no) = 0 and ds <> -1 ;

insert
overwrite table rws_pams_report_prd.dtp_pams_agent_account_book_flow partition(ds)
select a.account_book_flow_id
     , a.account_book_id
     , a.account_book_type
     , a.account_id
     , a.transaction_id
     , a.tran_type
     , a.reference_no
     , a.galaxy_order_no
     , a.ta_reference_no
     , case
           when a.account_book_flow_id = 512667 then 17840.38
           when a.account_book_flow_id = 162579 then 584343.67
           else a.pre_balance end                                                                         pre_balance
     , case
           when a.account_book_flow_id = 512667 then 17840.38
           when a.account_book_flow_id = 513179 then 1369255.36
           when a.account_book_flow_id = 162579 then 584343.67
           when a.account_book_flow_id = 498992 then 566817.54
           else a.cur_balance end                                                                         cur_balance
     , case
           when a.tran_type = 'REFUND_REVERSAL' and a.flow = 1 and a.charge > 0 then a.charge * -1
           else a.charge end                                                                              charge
     , a.flow
     , case
           when a.tran_type = 'REFUND_REVERSAL' and a.flow = 1 and a.gst_amount > 0
               then a.gst_amount * -1
           else a.gst_amount end                                                                          gst_amount
     , case
           when a.tran_type = 'REFUND_REVERSAL' and a.flow = 1 and a.bef_gst_amount > 0
               then a.bef_gst_amount * -1
           else a.bef_gst_amount end                                                                      bef_gst_amount
     , a.tax_ratio
     , a.invoice_no
     , a.source_transaction_id
     , a.source_transaction_time
     , a.source_transaction_desc
     , a.source_system
     , a.remark
     , a.status
     , case when b.pams_booking_id is not null then b.re_generate_transaction_date else a.status_time end status_time
     , case when b.pams_booking_id is not null then b.re_generate_transaction_date else a.create_time end create_tim
     , a.update_time
     , a.creator
     , a.updater
     , a.source_invoice_no
     , a.source_account_book_id
     , a.ds
from rws_pams_report_prd.dtp_pams_agent_account_book_flow a
         left join rws_pams_report_prd.dws_pams_update_transaction_date_for_regeneration_pfc_pcc b
                   on a.reference_no = b.pams_booking_id
where a.ds <> -1;



insert
OVERWRITE table rws_pams_report_prd.dtp_pams_agent_agent_commission_fee partition(ds)
select a.id
     , a.fee_id
     , a.agent_id
     , a.order_no
     , a.commission_type
     , a.commission_fee_amount
     , a.commission_tax_amount
     , a.commission_status
     , case
           when a.order_no = 'BME220605002025' then '2022-06-06 00:00:00'
           when b.pams_booking_id is not null and a.order_no not in ('BME220605002025')
               then b.re_generate_transaction_date
           else a.commission_status_time end commission_status_time
     , a.description
     , a.create_time
     , a.tpl_id
     , a.fee_start_date
     , a.fee_end_date
     , a.status
     , a.status_time
     , a.report_file
     , a.report_file_path
     , a.calculation_cycle
     , a.commission_gst_amount
     , a.ds
from rws_pams_report_prd.dtp_pams_agent_agent_commission_fee a
         left join rws_pams_report_prd.dws_pams_update_transaction_date_for_regeneration_pfc_pcc b
                   on a.order_no = b.pams_booking_id
where a.ds <> -1;



insert
OVERWRITE table rws_pams_report_prd.dtp_pams_trans_trans_order partition(ds)
select order_no
     , trans_type
     , trans_tpl_id
     , trans_channel
     , trans_status
     , status_desc
--,case when order_no in ('BME220613000746','BME220613000748','BME220614000681') 
--      then '2022-09-22 14:00:00' else trans_time end trans_time
     , case
           when order_no in ('BME220101001351') then '2022-01-27 14:00:00'
           when order_no in ('BME220727002731') then '2022-07-28 14:00:00'

           when order_no in ('BME220810002547') then '2022-08-11 14:00:00'
           when order_no in ('BME220812002866') then '2022-08-13 14:00:00'
           when order_no in ('BME220815001722') then '2022-08-16 14:00:00'
           when order_no in ('BME220815001723') then '2022-08-16 14:00:00'

           else trans_time end trans_time
     , trans_fee
     , revise_time
     , cancel_time
     , payment_no
     , payment_time
     , trans_month
     , create_time
     , comments
     , trans_voucher_fee
     , trans_net_fee
     , trans_voucher_code
     , voucher_denomination
     , order_language
     , sub_trans_status
     , payment_mode
     , relation_order_no
     , update_time
     , relation
     , activity_id
     , cancel_code
     , modify_time
     , create_by
     , update_by
     , external_order_no
     , payment_link
     , payment_card_type
     , approve_by
     , ds
from rws_pams_report_prd.dtp_pams_trans_trans_order
where ds <> -1;