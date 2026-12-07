# 02-bronze-jobs 索引 · new

50 个作业：`incremental/` 39 个，`full/` 11 个。

同一份脚本跑三个环境：表名用逻辑域，物理库由 `framework.t_connection` 解析。

| key | job | 目录 | 模式 | 湖内表 | 列数 | 策略 |
|---|---|---|---|---|---:|---|
| B001 | `dtp_pams_agent_account_book_f` | incremental/ | watermark_merge | `parms.bronze_raw_agent_account_book` | 21 | WATERMARK_MERGE_VERIFY |
| B002 | `dtp_pams_agent_account_book_flow_f` | incremental/ | watermark_merge | `parms.bronze_raw_agent_account_book_flow` | 35 | WATERMARK_MERGE_VERIFY |
| B003 | `dtp_pams_agent_account_withdrawal_admin_fee` | incremental/ | watermark_merge | `parms.bronze_raw_agent_account_withdrawal_admin_fee` | 14 | WATERMARK_MERGE_VERIFY |
| B004 | `dtp_pams_agent_agent_buyer_created_tax_invoice_f` | incremental/ | watermark_merge | `parms.bronze_raw_agent_agent_buyer_created_tax_invoice` | 26 | WATERMARK_MERGE |
| B005 | `dtp_pams_agent_agent_commission_calculate_attribute_f` | full/ | full_overwrite | `parms.bronze_raw_agent_agent_commission_calculate_attribute` | 10 | WATERMARK_CANDIDATE |
| B006 | `dtp_pams_agent_agent_commission_commodity_binding_f` | full/ | full_overwrite | `parms.bronze_raw_agent_agent_commission_commodity_binding` | 16 | WATERMARK_CANDIDATE |
| B007 | `dtp_pams_agent_agent_commission_commodity_catalog_f` | incremental/ | watermark_merge | `parms.bronze_raw_agent_agent_commission_commodity_catalog` | 14 | WATERMARK_INSERT_ONLY |
| B008 | `dtp_pams_agent_agent_commission_fee_commodity_f` | full/ | full_overwrite | `parms.bronze_raw_agent_agent_commission_fee_commodity` | 16 | FULL_ONLY_NO_TS |
| B009 | `dtp_pams_agent_agent_commission_fee_f` | full/ | full_overwrite | `parms.bronze_raw_agent_agent_commission_fee` | 24 | WATERMARK_CANDIDATE |
| B010 | `dtp_pams_agent_agent_commission_order_commodity_attribute_f` | full/ | full_overwrite | `parms.bronze_raw_agent_agent_commission_order_commodity_attribute` | 6 | FULL_ONLY_NO_TS |
| B011 | `dtp_pams_agent_agent_commission_order_commodity_catalog_f` | full/ | full_overwrite | `parms.bronze_raw_agent_agent_commission_order_commodity_catalog` | 10 | FULL_ONLY_NO_TS |
| B012 | `dtp_pams_agent_agent_commission_order_commodity_f` | full/ | full_overwrite | `parms.bronze_raw_agent_agent_commission_order_commodity` | 16 | WATERMARK_CANDIDATE |
| B013 | `dtp_pams_agent_agent_commission_order_f` | full/ | full_overwrite | `parms.bronze_raw_agent_agent_commission_order` | 14 | WATERMARK_CANDIDATE |
| B014 | `dtp_pams_agent_agent_commission_template_f` | full/ | full_overwrite | `parms.bronze_raw_agent_agent_commission_template` | 19 | WATERMARK_CANDIDATE |
| B015 | `dtp_pams_agent_agent_dictionary_f` | incremental/ | watermark_merge | `parms.bronze_raw_agent_agent_dictionary` | 11 | WATERMARK_INSERT_ONLY |
| B016 | `dtp_pams_agent_agent_order_invoice_mapping_f` | incremental/ | watermark_merge | `parms.bronze_raw_agent_agent_order_invoice_mapping` | 8 | WATERMARK_MERGE |
| B017 | `dtp_pams_agent_agent_reconcile_f` | incremental/ | watermark_merge | `parms.bronze_raw_agent_agent_reconcile` | 20 | WATERMARK_MERGE_VERIFY |
| B018 | `dtp_pams_agent_agent_sub_ta_profile_f` | incremental/ | watermark_merge | `parms.bronze_raw_agent_agent_sub_ta_profile` | 15 | WATERMARK_MERGE_VERIFY |
| B019 | `dtp_pams_agent_agent_sub_ta_relation_f` | incremental/ | watermark_merge | `parms.bronze_raw_agent_agent_sub_ta_relation` | 9 | WATERMARK_MERGE_VERIFY |
| B020 | `dtp_pams_agent_agent_ta_company_info_f` | incremental/ | watermark_merge | `parms.bronze_raw_agent_agent_ta_company_info` | 31 | WATERMARK_MERGE_VERIFY |
| B021 | `dtp_pams_agent_agent_ta_mapping_f` | incremental/ | watermark_merge | `parms.bronze_raw_agent_agent_ta_mapping` | 34 | WATERMARK_MERGE_VERIFY |
| B022 | `dtp_pams_paymt_pay_trans_order_detail_f` | incremental/ | watermark_merge | `bme.bronze_raw_payment_pay_trans_order_detail` | 15 | WATERMARK_MERGE_VERIFY |
| B023 | `dtp_pams_paymt_payment_gateway_config_f` | incremental/ | watermark_merge | `bme.bronze_raw_payment_payment_gateway_config` | 14 | WATERMARK_MERGE_VERIFY |
| B024 | `dtp_pams_paymt_payment_mpgs_trans_record_f` | incremental/ | watermark_merge | `bme.bronze_raw_payment_payment_mpgs_trans_record` | 14 | WATERMARK_INSERT_ONLY |
| B025 | `dtp_pams_paymt_payment_order_f` | incremental/ | watermark_merge | `bme.bronze_raw_payment_payment_order` | 15 | WATERMARK_MERGE_VERIFY |
| B026 | `dtp_pams_paymt_payment_sub_order_f` | incremental/ | watermark_merge | `bme.bronze_raw_payment_payment_sub_order` | 22 | WATERMARK_MERGE_VERIFY |
| B027 | `dtp_pams_prod_prod_common_config_f` | incremental/ | watermark_merge | `bme.bronze_raw_product_prod_common_config` | 21 | WATERMARK_MERGE_VERIFY |
| B028 | `dtp_pams_prod_prod_config_booking_category_f` | incremental/ | watermark_merge | `bme.bronze_raw_product_prod_config_booking_category` | 12 | WATERMARK_MERGE_VERIFY |
| B029 | `dtp_pams_prod_prod_content_f` | incremental/ | watermark_merge | `bme.bronze_raw_product_prod_content` | 11 | WATERMARK_MERGE |
| B030 | `dtp_pams_prod_prod_galaxy_plu_basic_f` | incremental/ | watermark_merge | `bme.bronze_raw_product_prod_galaxy_plu_basic` | 34 | WATERMARK_MERGE_VERIFY |
| B031 | `dtp_pams_prod_prod_galaxy_sub_item_plu_f` | incremental/ | watermark_merge | `bme.bronze_raw_product_prod_galaxy_sub_item_plu` | 34 | WATERMARK_MERGE_VERIFY |
| B032 | `dtp_pams_prod_prod_offer_attribute_f` | incremental/ | watermark_merge | `bme.bronze_raw_product_prod_offer_attribute` | 9 | WATERMARK_INSERT_ONLY |
| B033 | `dtp_pams_prod_prod_offer_detail_f` | incremental/ | watermark_merge | `bme.bronze_raw_product_prod_offer_detail` | 9 | WATERMARK_MERGE_VERIFY |
| B034 | `dtp_pams_prod_prod_offer_detail_group_f` | incremental/ | watermark_merge | `bme.bronze_raw_product_prod_offer_detail_group` | 10 | WATERMARK_MERGE_VERIFY |
| B035 | `dtp_pams_prod_prod_offer_profile_f` | incremental/ | watermark_merge | `bme.bronze_raw_product_prod_offer_profile` | 26 | WATERMARK_MERGE_VERIFY |
| B036 | `dtp_pams_prod_ticket_product_detail_f` | incremental/ | watermark_merge | `bme.bronze_raw_product_ticket_product_detail` | 28 | WATERMARK_MERGE |
| B037 | `dtp_pams_report_report_fixed_commission_support_f_prd` | incremental/ | watermark_merge | `bme.bronze_raw_report_report_fixed_commission_support` | 72 | WATERMARK_MERGE_VERIFY |
| B038 | `dtp_pams_trans_trans_order_customer_f` | incremental/ | watermark_merge | `bme.bronze_raw_transaction_trans_order_customer` | 38 | WATERMARK_INSERT_ONLY |
| B039 | `dtp_pams_trans_trans_order_delivery_f` | incremental/ | watermark_merge | `bme.bronze_raw_transaction_trans_order_delivery` | 22 | WATERMARK_MERGE |
| B040 | `dtp_pams_trans_trans_order_f` | incremental/ | watermark_merge | `bme.bronze_raw_transaction_trans_order` | 39 | WATERMARK_MERGE_VERIFY |
| B041 | `dtp_pams_trans_trans_order_fee_f` | incremental/ | watermark_merge | `bme.bronze_raw_transaction_trans_order_fee` | 13 | WATERMARK_INSERT_ONLY |
| B042 | `dtp_pams_trans_trans_order_offer_f` | incremental/ | watermark_merge | `bme.bronze_raw_transaction_trans_order_offer` | 14 | WATERMARK_INSERT_ONLY |
| B043 | `dtp_pams_trans_trans_order_offer_spec_f` | incremental/ | watermark_merge | `bme.bronze_raw_transaction_trans_order_offer_spec` | 10 | WATERMARK_INSERT_ONLY |
| B044 | `dtp_pams_trans_trans_order_spec_f` | incremental/ | watermark_merge | `bme.bronze_raw_transaction_trans_order_spec` | 10 | WATERMARK_MERGE_VERIFY |
| B045 | `dtp_pams_trans_trans_sub_order_product_f` | full/ | full_overwrite | `bme.bronze_raw_transaction_trans_sub_order_product` | 24 | WATERMARK_CANDIDATE |
| B046 | `dtp_pams_trans_trans_sub_order_product_fee_f` | incremental/ | watermark_merge | `bme.bronze_raw_transaction_trans_sub_order_product_fee` | 20 | WATERMARK_INSERT_ONLY |
| B047 | `dtp_pams_trans_trans_sub_order_product_spec_f` | incremental/ | watermark_merge | `bme.bronze_raw_transaction_trans_sub_order_product_spec` | 11 | WATERMARK_INSERT_ONLY |
| B048 | `dtp_pams_trans_trans_template_instance_f` | incremental/ | watermark_merge | `bme.bronze_raw_transaction_trans_template_instance` | 12 | WATERMARK_MERGE_VERIFY |
| B049 | `dtp_pams_user_user_role_f` | incremental/ | watermark_merge | `parms.bronze_raw_user_user_role` | 14 | WATERMARK_MERGE_VERIFY |
| B050 | `dtp_pams_user_user_user_role_f` | full/ | full_overwrite | `parms.bronze_raw_user_user_user_role` | 4 | FULL_ONLY_NO_PK |
