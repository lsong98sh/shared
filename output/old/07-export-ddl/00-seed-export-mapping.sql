-- 出湖映射种子：mapping_key -> 湖内源表 / MySQL 目标库表。
-- 作业里只有 MAPPING_KEY；换库换表只改这里。
-- 幂等：先删后插。

DELETE FROM framework.t_export_mapping;

INSERT INTO framework.t_export_mapping VALUES ('sit', 'G005', 'parms', 'gold_report_bmereport_report_attractions_sales', 'bmereport', 'report_attractions_sales_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G006', 'parms', 'gold_report_bmereport_report_attractions_sales_ta', 'bmereport', 'report_attractions_sales_ta_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G007', 'parms', 'gold_report_bmereport_report_ta_ar_account_balance_detail', 'bmereport', 'report_ta_ar_account_balance_detail_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G008', 'parms', 'gold_report_bmereport_report_ta_ar_account_balance_detail_ta', 'bmereport', 'report_ta_ar_account_balance_detail_ta_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G009', 'parms', 'gold_report_bmereport_report_ta_ewallet_account_balance_detail', 'bmereport', 'report_ta_ewallet_account_balance_detail_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G010', 'parms', 'gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta', 'bmereport', 'report_ta_ewallet_account_balance_detail_ta_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G011', 'parms', 'gold_report_bmereport_report_ta_ar_account_balance_summary', 'bmereport', 'report_ta_ar_account_balance_summary_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G012', 'parms', 'gold_report_bmereport_report_ta_ar_account_balance_summary_ta', 'bmereport', 'report_ta_ar_account_balance_summary_ta_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G013', 'parms', 'gold_report_bmereport_report_ta_ewallet_account_balance_summary', 'bmereport', 'report_ta_ewallet_account_balance_summary_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G014', 'parms', 'gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta', 'bmereport', 'report_ta_ewallet_account_balance_summary_ta_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G015', 'parms', 'gold_report_bmereport_report_buyer_created_tax_invoice', 'bmereport', 'report_buyer_created_tax_invoice_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G016', 'parms', 'gold_report_bmereport_report_detail_transaction', 'bmereport', 'report_detail_transaction_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G017', 'parms', 'gold_report_bmereport_report_fixed_commission', 'bmereport', 'report_fixed_commission_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G018', 'parms', 'gold_report_bmereport_report_fixed_commission_ta', 'bmereport', 'report_fixed_commission_ta_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G021', 'parms', 'gold_report_bmereport_report_tax_invoice', 'bmereport', 'report_tax_invoice_mf', NULL, true);
INSERT INTO framework.t_export_mapping VALUES ('sit', 'G022', 'parms', 'gold_report_bmereport_report_tax_invoice_ta', 'bmereport', 'report_tax_invoice_ta_mf', NULL, true);
