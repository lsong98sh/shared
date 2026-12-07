-- MaxCompute_SQL
-- ********************************************************************--
-- 所属主题: 数据属于哪个数据域或业务场景下---如交易域、运营数据报表
-- 功能描述: 数据记录的描述，如数据是什么、统计粒度等
-- 创建者: PRDTPAPPADM1@rws
-- 创建日期: 2021-04-06 16:57:53
-- 修改日期	修改人	修改内容
-- yyyymmdd	name	comment
-- ********************************************************************--
INSERT
OVERWRITE TABLE rws_pams_report_prd.report_Buyer_Created_Tax_Invoice_support PARTITION (ds='100031')
SELECT a.type
     , customer_name
     , pams_customer_id
     , people_soft_customer_id
     , galaxy_customer_id
     , bci_tax_invoice_date
     , bci_tax_invoice_month
     , bci_tax_invoice_number
     , pcc_date
     , pcc_number
     , gst_indicator
     , gst_code
     , total_amount_exc_gst
     , total_gst_amount
     , total_amount_inc_amount
     , main_ta_id
     , create_time
     , update_time
     , tax_invoice_or_credit_note_no
     , tax_invoice_or_credit_note_date
     , REGEXP_REPLACE(b1.gst_rate, '%', '') as gst_rate
FROM rws_pams_report_prd.dws_Buyer_Created_Tax_Invoice_Listing_Report a
         LEFT JOIN (SELECT filename, MAX(gst_rate) as gst_rate
                    FROM rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice
                    WHERE type = 'redress'
                      AND ds = '100031'
                    GROUP BY filename) b1
                   ON case when a.bci_tax_invoice_number != '' and a.bci_tax_invoice_number is not null then a.bci_tax_invoice_number
        else a.pcc_number
end = b1.filename
WHERE EXISTS (
    SELECT 1
    FROM rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice b
    WHERE case when a.bci_tax_invoice_number != '' and a.bci_tax_invoice_number is not null
               then a.bci_tax_invoice_number
           else a.pcc_number end = b.filename
      AND b.type = 'redress'
      AND b.ds = '100031'
)
  AND a.ds = '100031'

UNION ALL

SELECT a.type
     , customer_name
     , pams_customer_id
     , people_soft_customer_id
     , galaxy_customer_id
     , b.invoice_date                                           AS bci_tax_invoice_date
     , to_char(TO_DATE(b.invoice_date, 'yyyy-mm-dd'), 'yyyymm') AS invoice_month
     , CASE
           WHEN c.filename LIKE 'PFC%' THEN c.filename
           ELSE ''
    END                                                         AS bci_tax_invoice_number
     , CASE
           WHEN c.filename LIKE 'PCC%' THEN c.invoice_date
           ELSE ''
    END                                                         AS pcc_date
     , CASE
           WHEN c.filename LIKE 'PCC%' THEN c.filename
           ELSE ''
    END                                                         AS pcc_number
     , gst_indicator
     , gst_code
     , total_amount_exc_gst * -1
     , total_gst_amount * -1
     , total_amount_inc_amount * -1
     , main_ta_id
     , create_time
     , update_time
     , tax_invoice_or_credit_note_no || 'R'
     , c.invoice_date                                           AS tax_invoice_or_credit_note_date
     , CASE
           WHEN b.gst_rate IS NOT NULL THEN REGEXP_REPLACE(b.gst_rate, '%', '')
           WHEN c.gst_rate IS NOT NULL THEN REGEXP_REPLACE(c.gst_rate, '%', '')
           ELSE REGEXP_REPLACE(a.gst_rate, '%', '')
    END                                                         AS gst_rate
FROM rws_pams_report_prd.dws_Buyer_Created_Tax_Invoice_Listing_Report a
         JOIN rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice b
              ON case when a.bci_tax_invoice_number != '' and a.bci_tax_invoice_number is not null then a.bci_tax_invoice_number
                  else a.pcc_number
end = b.filename
                  AND b.type = 'redress'
                  AND b.ds = '100031'
         JOIN rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice c
              ON case when a.bci_tax_invoice_number != '' and a.bci_tax_invoice_number is not null
                      then a.bci_tax_invoice_number
                  else a.pcc_number
end = c.relation_no
                  AND c.type = 'rollback'
                  AND c.ds = '100031'
WHERE a.ds = '100031';