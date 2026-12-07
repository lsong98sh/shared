-- ---------------------------------------------------------------------------
-- key      : S031
-- job      : correct_trans_order
-- layer    : silver（更正表）
-- target   : parms.silver_job_sit_correct_trans_order
-- source   : bme.bronze_raw_bme_transaction_migration_test__trans_order
-- note     : 原 S001 第 3 段的硬编码 trans_time 订正（6 个单号），改为 silver 表 + UPDATE
-- ---------------------------------------------------------------------------

CREATE OR REPLACE TABLE parms.silver_job_sit_correct_trans_order USING DELTA AS
SELECT 
  order_no,
  trans_type,
  trans_tpl_id,
  trans_channel,
  trans_status,
  status_desc,
  trans_time,
  trans_fee,
  revise_time,
  cancel_time,
  payment_no,
  payment_time,
  trans_month,
  create_time,
  comments,
  trans_voucher_fee,
  trans_net_fee,
  trans_voucher_code,
  voucher_denomination,
  order_language,
  sub_trans_status,
  payment_mode,
  relation_order_no,
  update_time,
  relation,
  activity_id,
  cancel_code,
  modify_time,
  create_by,
  update_by,
  external_order_no,
  payment_link,
  payment_card_type,
  approve_by,
  test,
  promo_code,
  discount_amount,
  is_gaming
FROM bme.bronze_raw_bme_transaction_migration_test__trans_order;

UPDATE parms.silver_job_sit_correct_trans_order
   SET trans_time = '2022-01-27 14:00:00'
 WHERE order_no = 'BME220101001351';

UPDATE parms.silver_job_sit_correct_trans_order
   SET trans_time = '2022-07-28 14:00:00'
 WHERE order_no = 'BME220727002731';

UPDATE parms.silver_job_sit_correct_trans_order
   SET trans_time = '2022-08-11 14:00:00'
 WHERE order_no = 'BME220810002547';

UPDATE parms.silver_job_sit_correct_trans_order
   SET trans_time = '2022-08-13 14:00:00'
 WHERE order_no = 'BME220812002866';

UPDATE parms.silver_job_sit_correct_trans_order
   SET trans_time = '2022-08-16 14:00:00'
 WHERE order_no = 'BME220815001722';

UPDATE parms.silver_job_sit_correct_trans_order
   SET trans_time = '2022-08-16 14:00:00'
 WHERE order_no = 'BME220815001723';
