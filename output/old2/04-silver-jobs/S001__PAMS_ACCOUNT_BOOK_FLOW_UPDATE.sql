-- ---------------------------------------------------------------------------
-- key      : S001
-- job      : PAMS_ACCOUNT_BOOK_FLOW_UPDATE
-- layer    : silver
-- variant  : legacy
-- target(s): parms.silver_job_sit_dtp_pams_agent_account_book_flow, parms.silver_job_sit_dtp_pams_agent_agent_commission_fee
-- baseline : toolkit/_baseline/prd_dataworks/PAMS_ACCOUNT_BOOK_FLOW_UPDATE.sql
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'pipes': 0, 'decode': 0, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 0, 'datefunc': 0, 'trunc': 0, 'star': 0}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_dtp_pams_agent_account_book_flow: 列数不匹配 n=30 契约=32(期望 32)，跳过; silver_job_sit_dtp_pams_agent_agent_commission_fee: 20 列 1:1（已含 id）
CREATE OR REPLACE TABLE parms.silver_job_sit_dtp_pams_agent_account_book_flow USING DELTA AS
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
     , case when b.pams_booking_id is not null then b.re_generate_transaction_date else a.create_time end create_time
     , a.update_time
     , a.creator
     , a.updater
     , a.source_invoice_no
     , a.source_account_book_id
     
from pams.bronze_raw_rwsdb_sit_agent__account_book_flow a
         left join parms.silver_job_sit_dws_pams_update_transaction_date_for_regeneration_pfc_pcc b
                   on a.reference_no = b.pams_booking_id
;

CREATE OR REPLACE TABLE parms.silver_job_sit_dtp_pams_agent_agent_commission_fee USING DELTA AS
select
  a.id AS `id`,
  a.fee_id AS `fee_id`,
  a.agent_id AS `agent_id`,
  a.order_no AS `order_no`,
  a.commission_type AS `commission_type`,
  a.commission_fee_amount AS `commission_fee_amount`,
  a.commission_tax_amount AS `commission_tax_amount`,
  a.commission_status AS `commission_status`,
  case
           when a.order_no = 'BME220605002025' then '2022-06-06 00:00:00'
           when b.pams_booking_id is not null and a.order_no not in ('BME220605002025')
               then b.re_generate_transaction_date
           else a.commission_status_time end AS `commission_status_time`,
  a.description AS `description`,
  a.create_time AS `create_time`,
  a.tpl_id AS `tpl_id`,
  a.fee_start_date AS `fee_start_date`,
  a.fee_end_date AS `fee_end_date`,
  a.status AS `status`,
  a.status_time AS `status_time`,
  a.report_file AS `report_file`,
  a.report_file_path AS `report_file_path`,
  a.calculation_cycle AS `calculation_cycle`,
  a.commission_gst_amount AS `commission_gst_amount`
from pams.bronze_raw_rwsdb_sit_agent__agent_commission_fee a
         left join parms.silver_job_sit_dws_pams_update_transaction_date_for_regeneration_pfc_pcc b
                   on a.order_no = b.pams_booking_id
;
