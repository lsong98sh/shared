-- ---------------------------------------------------------------------------
-- key      : S017
-- job      : report_buyer_created_tax_invoice_support
-- layer    : silver
-- variant  : new
-- target(s): parms.silver_job_sit_report_buyer_created_tax_invoice_support
-- baseline : dataworks-new/_parse/code/report_buyer_created_tax_invoice_support.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'pipes': 1, 'decode': 0, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 6, 'datefunc': 2, 'trunc': 0, 'star': 0}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_report_buyer_created_tax_invoice_support: 22 列 1:1
CREATE OR REPLACE TABLE parms.silver_job_sit_report_buyer_created_tax_invoice_support USING DELTA AS
SELECT
  a.type AS `type`,
  customer_name AS `customer_name`,
  pams_customer_id AS `pams_customer_id`,
  people_soft_customer_id AS `people_soft_customer_id`,
  galaxy_customer_id AS `galaxy_customer_id`,
  bci_tax_invoice_date AS `bci_tax_invoice_date`,
  bci_tax_invoice_month AS `bci_tax_invoice_month`,
  bci_tax_invoice_number AS `bci_tax_invoice_number`,
  pcc_date AS `pcc_date`,
  pcc_number AS `pcc_number`,
  gst_indicator AS `gst_indicator`,
  gst_code AS `gst_code`,
  total_amount_exc_gst AS `total_amount_exc_gst`,
  total_gst_amount AS `total_gst_amount`,
  total_amount_inc_amount AS `total_amount_inc_amount`,
  main_ta_id AS `main_ta_id`,
  create_time AS `create_time`,
  update_time AS `update_time`,
  tax_invoice_or_credit_note_no AS `tax_invoice_or_credit_note_no`,
  tax_invoice_or_credit_note_date AS `tax_invoice_or_credit_note_date`,
  REGEXP_REPLACE(b1.gst_rate, '%', '') AS `gst_rate`,
  'PSFT' AS `source_system`
FROM parms.gold_report_bmereport_report_buyer_created_tax_invoice a
         LEFT JOIN (SELECT filename, MAX(gst_rate) as gst_rate
                    FROM parms.bronze_raw_agent_agent_buyer_created_tax_invoice
                    WHERE type = 'redress'
                      AND coalesce(source_system, 'PSFT') = 'PSFT' 
                    GROUP BY filename) b1
                   ON case when a.bci_tax_invoice_number != '' and a.bci_tax_invoice_number is not null then a.bci_tax_invoice_number
        else a.pcc_number
end = b1.filename
WHERE EXISTS (
    SELECT 1
    FROM parms.bronze_raw_agent_agent_buyer_created_tax_invoice b
    WHERE case when a.bci_tax_invoice_number != '' and a.bci_tax_invoice_number is not null
               then a.bci_tax_invoice_number
           else a.pcc_number end = b.filename
      AND b.type = 'redress'
      AND coalesce(b.source_system, 'PSFT') = 'PSFT' 
)
  AND coalesce(a.source_system, 'PSFT') = 'PSFT' 

UNION ALL

SELECT
  a.type AS `type`,
  customer_name AS `customer_name`,
  pams_customer_id AS `pams_customer_id`,
  people_soft_customer_id AS `people_soft_customer_id`,
  galaxy_customer_id AS `galaxy_customer_id`,
  b.invoice_date AS `bci_tax_invoice_date`,
  date_format(to_date(b.invoice_date, 'yyyy-MM-dd'), 'yyyyMM') AS `bci_tax_invoice_month`,
  CASE
           WHEN c.filename LIKE 'PFC%' THEN c.filename
           ELSE ''
    END AS `bci_tax_invoice_number`,
  CASE
           WHEN c.filename LIKE 'PCC%' THEN c.invoice_date
           ELSE ''
    END AS `pcc_date`,
  CASE
           WHEN c.filename LIKE 'PCC%' THEN c.filename
           ELSE ''
    END AS `pcc_number`,
  gst_indicator AS `gst_indicator`,
  gst_code AS `gst_code`,
  total_amount_exc_gst * -1 AS `total_amount_exc_gst`,
  total_gst_amount * -1 AS `total_gst_amount`,
  total_amount_inc_amount * -1 AS `total_amount_inc_amount`,
  main_ta_id AS `main_ta_id`,
  create_time AS `create_time`,
  update_time AS `update_time`,
  concat(tax_invoice_or_credit_note_no, 'R') AS `tax_invoice_or_credit_note_no`,
  c.invoice_date AS `tax_invoice_or_credit_note_date`,
  CASE
           WHEN b.gst_rate IS NOT NULL THEN REGEXP_REPLACE(b.gst_rate, '%', '')
           WHEN c.gst_rate IS NOT NULL THEN REGEXP_REPLACE(c.gst_rate, '%', '')
           ELSE REGEXP_REPLACE(a.gst_rate, '%', '')
    END AS `gst_rate`,
  'PSFT' AS `source_system`
FROM parms.gold_report_bmereport_report_buyer_created_tax_invoice a
         JOIN parms.bronze_raw_agent_agent_buyer_created_tax_invoice b
              ON case when a.bci_tax_invoice_number != '' and a.bci_tax_invoice_number is not null then a.bci_tax_invoice_number
                  else a.pcc_number
end = b.filename
                  AND b.type = 'redress'
                  AND coalesce(b.source_system, 'PSFT') = 'PSFT' 
         JOIN parms.bronze_raw_agent_agent_buyer_created_tax_invoice c
              ON case when a.bci_tax_invoice_number != '' and a.bci_tax_invoice_number is not null
                      then a.bci_tax_invoice_number
                  else a.pcc_number
end = c.relation_no
                  AND c.type = 'rollback'
                  AND coalesce(c.source_system, 'PSFT') = 'PSFT' 
WHERE coalesce(a.source_system, 'PSFT') = 'PSFT';
