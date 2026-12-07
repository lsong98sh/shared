--MaxCompute_SQL
--********************************************************************--
--所属主题: 数据属于哪个数据域或业务场景下---如交易域、运营数据报表
--功能描述: 数据记录的描述，如数据是什么、统计粒度等
--创建者: fuhaij.rven@rws
--创建日期: 2021-03-17 20:32:11
--修改日期	修改人	修改内容
--yyyymmdd	name	comment
--********************************************************************--


insert
overwrite table rws_pams_report_prd.report_tax_invoice_support partition (ds = '100031')

select a.type,
       customer_name,
       customer_group,
       customer_group_name,
       category_type,
       category_name,
       people_soft_customer_id,
       pams_customer_id,
       galaxy_customer_id,
       invoice_date,
       invoice_number,
       item_description,
       gst_code,
       invoice_amount_exc_gst,
       gst_amount,
       invoice_amount_inc_gst,
       payment_date,
       payment_month,
       payment_type,
       payment_id,
       payment_reference_id,
       main_ta_id,
       create_time,
       update_time,
       incentive_amount_exc_gst,
       incentive_gst_amount,
       incentive_amount_inc_gst,
       account_book_flow_id,
       tax_invoice_number,
       admin_fee,
       admin_fee_before_gst,
       admin_fee_gst_amount
from rws_pams_report_prd.dws_Tax_Invoice_Listing_Report a
where exists (select 1
              from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice b
              where a.invoice_number = b.filename
                and b.type = 'redress'
                and b.ds = '100031')
  and a.ds = '100031'
union all
select a.type,
       customer_name,
       customer_group,
       customer_group_name,
       category_type,
       category_name,
       people_soft_customer_id,
       pams_customer_id,
       galaxy_customer_id,
       b.invoice_date                      as invoice_date,
       c.filename                          as invoice_number,
       'Reversal for ' || a.invoice_number as item_description,
       gst_code,
       invoice_amount_exc_gst * -1,
       gst_amount * -1,
       invoice_amount_inc_gst * -1,
       payment_date,
       payment_month,
       payment_type,
       payment_id,
       payment_reference_id,
       main_ta_id,
       create_time,
       update_time,
       incentive_amount_exc_gst * -1,
       incentive_gst_amount * -1,
       incentive_amount_inc_gst * -1,
       account_book_flow_id,
       tax_invoice_number,
       admin_fee,
       admin_fee_before_gst,
       admin_fee_gst_amount
from rws_pams_report_prd.dws_Tax_Invoice_Listing_Report a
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

where a.ds = '100031';