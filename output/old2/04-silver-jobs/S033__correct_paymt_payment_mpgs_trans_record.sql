-- ---------------------------------------------------------------------------
-- key      : S033
-- job      : correct_paymt_payment_mpgs_trans_record
-- layer    : silver（更正表）
-- target   : parms.silver_job_sit_correct_paymt_payment_mpgs_trans_record
-- source   : bme.bronze_raw_bmepaymentsit__payment_mpgs_trans_record
-- note     : 原 S008 的静态排除（id=355049），改为 silver 表 + DELETE
-- ---------------------------------------------------------------------------

CREATE OR REPLACE TABLE parms.silver_job_sit_correct_paymt_payment_mpgs_trans_record USING DELTA AS
SELECT 
  id,
  payment_order_id,
  payment_sub_order_id,
  mpgs_order_id,
  transaction_id,
  transaction_type,
  payment_gateway_id,
  month,
  create_time,
  result,
  amount,
  currency
FROM bme.bronze_raw_bmepaymentsit__payment_mpgs_trans_record;

DELETE FROM parms.silver_job_sit_correct_paymt_payment_mpgs_trans_record
 WHERE `id` = 355049;
