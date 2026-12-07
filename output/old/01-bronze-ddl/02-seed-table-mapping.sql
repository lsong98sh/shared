-- 表映射种子：mapping_key -> 源库 / 源表 / 湖内 schema / 湖内表。
-- 作业里只有 MAPPING_KEY，没有表名；换库换表只改这里。
-- 幂等：先删后插。

DELETE FROM framework.t_table_mapping;

INSERT INTO framework.t_table_mapping VALUES ('sit', 'B002', 'agent', 'account_book_flow', 'parms', 'bronze_raw_agent_account_book_flow', 'UPDATE_TIME', 'account_book_flow_id', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B003', 'agent', 'account_withdrawal_admin_fee', 'parms', 'bronze_raw_agent_account_withdrawal_admin_fee', 'UPDATE_TIME', 'id', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B004', 'agent', 'agent_buyer_created_tax_invoice', 'parms', 'bronze_raw_agent_agent_buyer_created_tax_invoice', 'updated_time', 'id', 'WATERMARK_MERGE', 'coalesce(`status`, ''-1'') <> ''stop''', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B006', 'agent', 'agent_commission_commodity_binding', 'parms', 'bronze_raw_agent_agent_commission_commodity_binding', 'status_time', 'id', 'WATERMARK_CANDIDATE', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B007', 'agent', 'agent_commission_commodity_catalog', 'parms', 'bronze_raw_agent_agent_commission_commodity_catalog', 'create_time', 'id', 'WATERMARK_INSERT_ONLY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B008', 'agent', 'agent_commission_fee_commodity', 'parms', 'bronze_raw_agent_agent_commission_fee_commodity', '', 'id', 'FULL_ONLY_NO_TS', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B009', 'agent', 'agent_commission_fee', 'parms', 'bronze_raw_agent_agent_commission_fee', 'commission_status_time', 'id', 'WATERMARK_CANDIDATE', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B010', 'agent', 'agent_commission_order_commodity_attribute', 'parms', 'bronze_raw_agent_agent_commission_order_commodity_attribute', '', 'id', 'FULL_ONLY_NO_TS', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B011', 'agent', 'agent_commission_order_commodity_catalog', 'parms', 'bronze_raw_agent_agent_commission_order_commodity_catalog', '', 'id', 'FULL_ONLY_NO_TS', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B012', 'agent', 'agent_commission_order_commodity', 'parms', 'bronze_raw_agent_agent_commission_order_commodity', 'commodity_start_date', 'id', 'WATERMARK_CANDIDATE', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B013', 'agent', 'agent_commission_order', 'parms', 'bronze_raw_agent_agent_commission_order', 'order_time', 'id', 'WATERMARK_CANDIDATE', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B014', 'agent', 'agent_commission_template', 'parms', 'bronze_raw_agent_agent_commission_template', 'status_time', 'id', 'WATERMARK_CANDIDATE', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B015', 'agent', 'agent_dictionary', 'parms', 'bronze_raw_agent_agent_dictionary', 'CREATE_TIME', 'id', 'WATERMARK_INSERT_ONLY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B018', 'agent', 'agent_ta_company_info', 'parms', 'bronze_raw_agent_agent_ta_company_info', 'update_time', 'id', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B019', 'agent', 'agent_ta_mapping', 'parms', 'bronze_raw_agent_agent_ta_mapping', 'update_time', 'id', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B021', 'payment', 'payment_gateway_config', 'bme', 'bronze_raw_payment_payment_gateway_config', 'UPDATE_TIME', 'id', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B022', 'payment', 'payment_mpgs_trans_record', 'bme', 'bronze_raw_payment_payment_mpgs_trans_record', 'CREATE_TIME', 'id,month', 'WATERMARK_INSERT_ONLY', '`id` <> 355049', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B023', 'payment', 'payment_order', 'bme', 'bronze_raw_payment_payment_order', 'UPDATE_TIME', 'id,month', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B024', 'payment', 'payment_sub_order', 'bme', 'bronze_raw_payment_payment_sub_order', 'UPDATE_TIME', 'id,month', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B025', 'product', 'prod_common_config', 'bme', 'bronze_raw_product_prod_common_config', 'MODIFY_TIME', 'id', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B026', 'product', 'prod_config_booking_category', 'bme', 'bronze_raw_product_prod_config_booking_category', 'UPDATE_TIME', 'id', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B027', 'product', 'prod_content', 'bme', 'bronze_raw_product_prod_content', 'UPDATE_TIME', 'id', 'WATERMARK_MERGE', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B028', 'product', 'prod_galaxy_plu_basic', 'bme', 'bronze_raw_product_prod_galaxy_plu_basic', 'MODIFY_TIME', 'id', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B033', 'product', 'prod_offer_profile', 'bme', 'bronze_raw_product_prod_offer_profile', 'UPDATE_TIME', 'id', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B035', 'transaction', 'trans_order_customer', 'bme', 'bronze_raw_transaction_trans_order_customer', 'create_time', 'order_cust_id,trans_month', 'WATERMARK_INSERT_ONLY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B036', 'transaction', 'trans_order_delivery', 'bme', 'bronze_raw_transaction_trans_order_delivery', 'update_time', 'id,trans_month', 'WATERMARK_MERGE', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B037', 'transaction', 'trans_order', 'bme', 'bronze_raw_transaction_trans_order', 'update_time', 'order_no,trans_month', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B038', 'transaction', 'trans_order_fee', 'bme', 'bronze_raw_transaction_trans_order_fee', 'create_time', 'order_fee_id,trans_month', 'WATERMARK_INSERT_ONLY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B039', 'transaction', 'trans_order_offer', 'bme', 'bronze_raw_transaction_trans_order_offer', 'create_time', 'offer_id,trans_month', 'WATERMARK_INSERT_ONLY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B040', 'transaction', 'trans_order_offer_spec', 'bme', 'bronze_raw_transaction_trans_order_offer_spec', 'create_time', 'order_offer_spec_id', 'WATERMARK_INSERT_ONLY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B041', 'transaction', 'trans_order_spec', 'bme', 'bronze_raw_transaction_trans_order_spec', 'update_time', 'id,trans_month', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B042', 'transaction', 'trans_sub_order_product', 'bme', 'bronze_raw_transaction_trans_sub_order_product', 'inure_time', 'sub_order_prod_id,trans_month', 'WATERMARK_CANDIDATE', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B043', 'transaction', 'trans_sub_order_product_fee', 'bme', 'bronze_raw_transaction_trans_sub_order_product_fee', 'create_time', 'subs_order_prod_fee_id,trans_month', 'WATERMARK_INSERT_ONLY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B044', 'transaction', 'trans_sub_order_product_spec', 'bme', 'bronze_raw_transaction_trans_sub_order_product_spec', 'create_time', 'sub_order_prod_spec_id,trans_month', 'WATERMARK_INSERT_ONLY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B046', 'user', 'user_role', 'parms', 'bronze_raw_user_user_role', 'UPDATE_DATE', 'id', 'WATERMARK_MERGE_VERIFY', '', 8, true, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B047', 'user', 'user_user_role', 'parms', 'bronze_raw_user_user_user_role', '', '', 'FULL_ONLY_NO_PK', '', 1, false, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B053', 'report', 'report_fixed_commission_support', 'bme', 'bronze_raw_report_report_fixed_commission_support', '', '', 'FULL_ONLY_NO_PK', '', 1, false, true);
INSERT INTO framework.t_table_mapping VALUES ('sit', 'B055', 'product', 'ticket_product_detail', 'bme', 'bronze_raw_product_ticket_product_detail', '', 'plu_code', 'FULL_ONLY_NO_TS', '', 8, true, true);
