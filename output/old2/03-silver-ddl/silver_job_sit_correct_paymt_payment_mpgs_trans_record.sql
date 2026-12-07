-- 更正表：silver_job_sit_correct_paymt_payment_mpgs_trans_record
-- 源：bme.bronze_raw_bmepaymentsit__payment_mpgs_trans_record
-- 列结构照抄 EDH_RAW 的实际定义；作业用 CREATE OR REPLACE ... AS SELECT *，实际列以源为准
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_correct_paymt_payment_mpgs_trans_record (
    `id` BIGINT,
    `payment_order_id` INT,
    `payment_sub_order_id` BIGINT,
    `mpgs_order_id` STRING,
    `transaction_id` STRING,
    `transaction_type` STRING,
    `payment_gateway_id` STRING,
    `month` INT,
    `create_time` TIMESTAMP,
    `result` STRING,
    `amount` DECIMAL(18,2),
    `currency` STRING
) USING DELTA;
