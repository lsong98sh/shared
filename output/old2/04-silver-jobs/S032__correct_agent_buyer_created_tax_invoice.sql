-- ---------------------------------------------------------------------------
-- key      : S032
-- job      : correct_agent_buyer_created_tax_invoice
-- layer    : silver（更正表）
-- target   : parms.silver_job_sit_correct_agent_buyer_created_tax_invoice
-- source   : pams.bronze_raw_rwsdb_sit_agent__agent_buyer_created_tax_invoice
-- note     : 原 S007 第 1 段的 status 过滤，改为 silver 表 + DELETE
-- ---------------------------------------------------------------------------

CREATE OR REPLACE TABLE parms.silver_job_sit_correct_agent_buyer_created_tax_invoice USING DELTA AS
SELECT 
  id,
  filename,
  invoice_date,
  ta_id,
  ta_name,
  account_id,
  account_book_id,
  creator_id,
  creator_name,
  created_time,
  updater_id,
  updater_name,
  updated_time,
  transaction_date_from,
  transaction_date_to,
  status,
  type,
  relation_no,
  agent_code,
  invoice_fee_amount,
  gst_rate
FROM pams.bronze_raw_rwsdb_sit_agent__agent_buyer_created_tax_invoice;

DELETE FROM parms.silver_job_sit_correct_agent_buyer_created_tax_invoice
 WHERE coalesce(`status`, '-1') = 'stop';
