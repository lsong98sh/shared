-- ---------------------------------------------------------------------------
-- key      : S002
-- job      : dtp_pams_agent_agent_buyer_created_tax_invoice_merge
-- layer    : silver
-- variant  : new
-- target(s): parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge
-- baseline : dataworks-new/_parse/code/dtp_pams_agent_agent_buyer_created_tax_invoice_merge.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'pipes': 0, 'decode': 0, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 4, 'datefunc': 0, 'trunc': 0, 'star': 1, 'dropped_ddl': 1}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge: 22 列 1:1（已含 id）
CREATE OR REPLACE TABLE parms.silver_job_sit_dtp_pams_agent_agent_buyer_created_tax_invoice_merge USING DELTA AS
SELECT
  distinct a1.id AS `id`,
  a1.filename AS `filename`,
  coalesce(substr(reation_no_transaction_date_to, 1, 10), a1.invoice_date) AS `invoice_date`,
  a1.ta_id AS `ta_id`,
  a1.ta_name AS `ta_name`,
  a1.account_id AS `account_id`,
  a1.account_book_id AS `account_book_id`,
  a1.transaction_date_from AS `transaction_date_from`,
  a1.transaction_date_to AS `transaction_date_to`,
  a1.status AS `status`,
  a1.type AS `type`,
  coalesce(a1.relation_no, a3.filename) AS `relation_no`,
  a1.created_time AS `created_time`,
  a2.reation_no_transaction_date_from AS `reation_no_transaction_date_from`,
  a2.reation_no_transaction_date_to AS `reation_no_transaction_date_to`,
  a1.invoice_date AS `raw_invoice_date`,
  a1.gst_rate AS `gst_rate`,
  a1.agent_code AS `agent_code`,
  a1.invoice_fee_amount AS `invoice_fee_amount`,
  coalesce(a1.source_system, 'PSFT') AS `source_system`,
  a1.commission_invoice_no AS `commission_invoice_no`,
  a1.fliptopup_invoice_no AS `fliptopup_invoice_no`
FROM (SELECT id,
             filename,
             invoice_date,
             ta_id,
             ta_name,
             account_id,
             account_book_id,
             transaction_date_from,
             transaction_date_to,
             status,
             type,
             relation_no,
             created_time,
             gst_rate,
             
             agent_code,
             invoice_fee_amount,
             source_system,
             commission_invoice_no,
             fliptopup_invoice_no
      FROM parms.bronze_raw_agent_agent_buyer_created_tax_invoice
      ) a1
         left join (select distinct a.ta_id,
                                    a.account_id,
                                    a.account_book_id,
                                    a.status,
                                    a.type,
                                    a.relation_no,
                                    b.transaction_date_from reation_no_transaction_date_from,
                                    b.transaction_date_to   reation_no_transaction_date_to
                    from (SELECT distinct ta_id,
                                          ta_name,
                                          account_id,
                                          account_book_id,
                                          status,
                                          type,
                                          relation_no
                          FROM parms.bronze_raw_agent_agent_buyer_created_tax_invoice
                          WHERE type in ('normal', 'rollback')
                            and status = 'complete'
                            and (
                              relation_no is not null
                                  or length(relation_no) > 0
                              ) ) a
                             inner join (select filename,
                                                ta_Id,
                                                account_id,
                                                account_book_id,
                                                transaction_date_from,
                                                transaction_date_to
                                         from parms.bronze_raw_agent_agent_buyer_created_tax_invoice
                                         ) b on a.relation_no = b.filename
                        and a.ta_id = b.ta_id
                        and a.account_Id = b.account_id
                        and a.account_book_id = b.account_book_id) a2 ON a1.relation_no = a2.relation_no
    AND a1.ta_id = a2.ta_id
    AND a1.account_id = a2.account_id
    AND a1.account_book_id = a2.account_book_id
         LEFT JOIN
     (SELECT distinct filename,
                      relation_no
      FROM parms.bronze_raw_agent_agent_buyer_created_tax_invoice
      WHERE type = 'normal'
        and status = 'complete'
        and (
          relation_no is not null
              or length(relation_no) > 0
          ) ) a3 on a1.filename = a3.relation_No;
