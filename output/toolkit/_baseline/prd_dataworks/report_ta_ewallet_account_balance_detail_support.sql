--MaxCompute_SQL
--********************************************************************--
--所属主题: 数据属于哪个数据域或业务场景下---如交易域、运营数据报表
--功能描述: 数据记录的描述，如数据是什么、统计粒度等
--创建者: fuhaij.rven@rws
--创建日期: 2021-03-17 20:30:04
--修改日期	修改人	修改内容
--yyyymmdd	name	comment
--********************************************************************--


insert
overwrite table rws_pams_report_prd.report_ta_ewallet_account_balance_detail_support partition (ds = '100031')

select transaction_date,
       transaction_month,
       customer_name,
       customer_group,
       customer_group_name,
       category_type,
       category_name,
       people_soft_customer_id,
       pams_customer_id,
       galaxy_customer_id,
       transaction_type,
       invoice_date,
       invoice_number,
       pams_order_no,
       GALAXY_ORDER_NO,
       invoice_amount_exc_gst,
       invoice_gst_amount,
       invoice_amount_inc_gst,
       ta_reference_no,
       main_ta_id,
       create_time,
       update_time,
       commission_amount_exc_gst,
       commission_gst_amount,
       commission_amount_inc_gst,
       closing_balance,
       threshold,
       opening_balance,
       account_book_flow_id,
       tax_invoice_or_credit_note_no,
       tax_invoice_number,
       admin_fee,
       admin_fee_before_gst,
       admin_fee_gst_amount
from rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet a
where exists (select 1
              from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice b
              where a.invoice_number = b.filename
                and b.type = 'redress'
                and b.ds = '100031')
  and a.ds = '100031'
  and a.invoice_number not like 'PCC%'
union all
select b.invoice_date as transaction_date,
       transaction_month,
       customer_name,
       customer_group,
       customer_group_name,
       category_type,
       category_name,
       people_soft_customer_id,
       pams_customer_id,
       galaxy_customer_id,
       transaction_type,
       b.invoice_date as invoice_date,
       c.filename     as invoice_number,
       pams_order_no,
       GALAXY_ORDER_NO,
       invoice_amount_exc_gst * -1,
       invoice_gst_amount * -1,
       invoice_amount_inc_gst * -1,
       ta_reference_no,
       main_ta_id,
       create_time,
       update_time,
       commission_amount_exc_gst * -1,
       commission_gst_amount * -1,
       commission_amount_inc_gst * -1,
       closing_balance,
       threshold,
       opening_balance,
       account_book_flow_id,
       tax_invoice_or_credit_note_no || 'R',
       tax_invoice_number,
       admin_fee,
       admin_fee_before_gst,
       admin_fee_gst_amount
from rws_pams_report_prd.dws_TA_account_balance_detail_report_for_eWallet a
         join
     rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice b
     on a.invoice_number = b.filename
         and b.type = 'redress'
         and b.ds = '100031'
         join
     rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice c
     on a.invoice_number = c.relation_no
         and c.type = 'rollback'
         and c.ds = '100031'
where a.ds = '100031'
  and a.invoice_number not like 'PCC%';