-- 更正表：silver_job_sit_correct_agent_buyer_created_tax_invoice
-- 源：pams.bronze_raw_rwsdb_sit_agent__agent_buyer_created_tax_invoice
-- 列结构照抄 EDH_RAW 的实际定义；作业用 CREATE OR REPLACE ... AS SELECT *，实际列以源为准
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_correct_agent_buyer_created_tax_invoice (
    `id` BIGINT,
    `filename` STRING,
    `invoice_date` TIMESTAMP,
    `ta_id` BIGINT,
    `ta_name` STRING,
    `account_id` BIGINT,
    `account_book_id` BIGINT,
    `creator_id` BIGINT,
    `creator_name` STRING,
    `created_time` TIMESTAMP,
    `updater_id` BIGINT,
    `updater_name` STRING,
    `updated_time` TIMESTAMP,
    `transaction_date_from` TIMESTAMP,
    `transaction_date_to` TIMESTAMP,
    `status` STRING,
    `type` STRING,
    `relation_no` STRING,
    `agent_code` STRING,
    `invoice_fee_amount` DECIMAL(23,2),
    `gst_rate` STRING
) USING DELTA;
