-- ===========================================================================
-- 出湖表建表脚本（全部一次性执行）
-- 目标库：bmereport
-- 表数  ：16
-- 说明  ：表名 = 报表表名 + _mf；列类型取自契约，不照抄 UAT DDL。
-- 幂等  ：IF NOT EXISTS，重复执行安全。
-- ===========================================================================

SET NAMES utf8mb4;

-- G001  bmereport.report_attractions_sales_mf
-- ---------------------------------------------------------------------------
-- key      : G001
-- job      : pams_report_AttractionsSalesReport_rws
-- layer    : export
-- target   : bmereport.report_attractions_sales_mf
-- source   : 湖内 parms.gold_report_bmereport_report_attractions_sales
-- columns  : 83  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_attractions_sales_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_attractions_sales.id',
  `source` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales.source',
  `country_of_residence` varchar(128) COMMENT 'gold gold_report_bmereport_report_attractions_sales.country_of_residence',
  `pams_booking_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.pams_booking_id',
  `galaxy_order_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.galaxy_order_id',
  `order_status` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales.order_status',
  `order_date` datetime COMMENT 'gold gold_report_bmereport_report_attractions_sales.order_date',
  `order_year` int(4) COMMENT 'gold gold_report_bmereport_report_attractions_sales.order_year',
  `order_month` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales.order_month',
  `order_week` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales.order_week',
  `order_day` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales.order_day',
  `validity_start_date` datetime COMMENT 'gold gold_report_bmereport_report_attractions_sales.validity_start_date',
  `validity_start_year` int(4) COMMENT 'gold gold_report_bmereport_report_attractions_sales.validity_start_year',
  `validity_start_quarter` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales.validity_start_quarter',
  `validity_start_month` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales.validity_start_month',
  `validity_start_week` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales.validity_start_week',
  `validity_start_day` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales.validity_start_day',
  `show_time` datetime COMMENT 'gold gold_report_bmereport_report_attractions_sales.show_time',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.pams_customer_id',
  `galaxy_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.galaxy_customer_id',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_attractions_sales.customer_name',
  `category_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.category_type',
  `category_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.category_name',
  `customer_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.customer_group',
  `customer_group_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.customer_group_name',
  `account_manager` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.account_manager',
  `ta_market` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.ta_market',
  `ta_market_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.ta_market_name',
  `plu` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.plu',
  `plu_description` varchar(512) COMMENT 'gold gold_report_bmereport_report_attractions_sales.plu_description',
  `offer_code` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.offer_code',
  `item_description` text COMMENT 'gold gold_report_bmereport_report_attractions_sales.item_description',
  `age_group` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales.age_group',
  `quantity_ordered` int(8) COMMENT 'gold gold_report_bmereport_report_attractions_sales.quantity_ordered',
  `quantity_issued` int(8) COMMENT 'gold gold_report_bmereport_report_attractions_sales.quantity_issued',
  `quantity_used` int(8) COMMENT 'gold gold_report_bmereport_report_attractions_sales.quantity_used',
  `ticket_balance` int(8) COMMENT 'gold gold_report_bmereport_report_attractions_sales.ticket_balance',
  `no_of_tickets_expired` int(4) COMMENT 'gold gold_report_bmereport_report_attractions_sales.no_of_tickets_expired',
  `unit_price` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.unit_price',
  `total_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.total_amount_inc_gst',
  `total_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.total_amount_exc_gst',
  `fixed_commission_amount_excl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.fixed_commission_amount_excl_gst',
  `fixed_commission_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.fixed_commission_gst',
  `fixed_commission_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.fixed_commission_inc_gst',
  `net_sales_revenue` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.net_sales_revenue',
  `commission_model` char(1) COMMENT 'gold gold_report_bmereport_report_attractions_sales.commission_model',
  `theme_park` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.theme_park',
  `day_admission` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.day_admission',
  `ticket_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales.ticket_type',
  `order_lead_time` int(8) COMMENT 'gold gold_report_bmereport_report_attractions_sales.order_lead_time',
  `payment_mode` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales.payment_mode',
  `delivery_method` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales.delivery_method',
  `payment_date` datetime COMMENT 'gold gold_report_bmereport_report_attractions_sales.payment_date',
  `trans_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_attractions_sales.trans_month',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_attractions_sales.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_attractions_sales.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_attractions_sales.update_time',
  `order_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales.order_type',
  `sub_customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_attractions_sales.sub_customer_name',
  `sub_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.sub_customer_id',
  `offer_name` varchar(256) COMMENT 'gold gold_report_bmereport_report_attractions_sales.offer_name',
  `offer_quantity_ordered` int(8) COMMENT 'gold gold_report_bmereport_report_attractions_sales.offer_quantity_ordered',
  `offer_quantity_issued` int(8) COMMENT 'gold gold_report_bmereport_report_attractions_sales.offer_quantity_issued',
  `offer_unit_price` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.offer_unit_price',
  `total_amount_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.total_amount_gst',
  `total_offer_amount_excl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.total_offer_amount_excl_gst',
  `total_offer_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.total_offer_gst_amount',
  `total_offer_amount_incl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.total_offer_amount_incl_gst',
  `offer_commission_amount_excl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.offer_commission_amount_excl_gst',
  `offer_commission_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.offer_commission_gst_amount',
  `offer_commission_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.offer_commission_amount_inc_gst',
  `payment_amount_by_plu` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales.payment_amount_by_plu',
  `settlement_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales.settlement_type',
  `payment_reference_id` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales.payment_reference_id',
  `invoice_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales.invoice_no',
  `created_by` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales.created_by',
  `user_role_for_created` varchar(1000) COMMENT 'gold gold_report_bmereport_report_attractions_sales.user_role_for_created',
  `process_by` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales.process_by',
  `user_role_for_process` varchar(1000) COMMENT 'gold gold_report_bmereport_report_attractions_sales.user_role_for_process',
  `ta_reference_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales.ta_reference_no',
  `theme_park_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_attractions_sales.theme_park_name',
  `trans_time` datetime COMMENT 'gold gold_report_bmereport_report_attractions_sales.trans_time',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales.gst_rate',
  PRIMARY KEY (`id`, `trans_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_AttractionsSalesReport_rws 出湖表（_mf）';


-- G002  bmereport.report_attractions_sales_ta_mf
-- ---------------------------------------------------------------------------
-- key      : G002
-- job      : pams_report_AttractionsSalesReport_ta
-- layer    : export
-- target   : bmereport.report_attractions_sales_ta_mf
-- source   : 湖内 parms.gold_report_bmereport_report_attractions_sales_ta
-- columns  : 56  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_attractions_sales_ta_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.id',
  `source` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.source',
  `country_of_residence` varchar(128) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.country_of_residence',
  `pams_booking_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.pams_booking_id',
  `galaxy_order_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.galaxy_order_id',
  `order_status` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.order_status',
  `order_date` datetime COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.order_date',
  `order_year` int(4) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.order_year',
  `order_month` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.order_month',
  `order_week` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.order_week',
  `order_day` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.order_day',
  `validity_start_date` datetime COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.validity_start_date',
  `validity_start_year` int(4) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.validity_start_year',
  `validity_start_quarter` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.validity_start_quarter',
  `validity_start_month` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.validity_start_month',
  `validity_start_week` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.validity_start_week',
  `validity_start_day` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.validity_start_day',
  `show_time` datetime COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.show_time',
  `offer_code` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.offer_code',
  `age_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.age_group',
  `theme_park` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.theme_park',
  `day_admission` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.day_admission',
  `ticket_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.ticket_type',
  `payment_mode` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.payment_mode',
  `delivery_method` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.delivery_method',
  `payment_date` datetime COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.payment_date',
  `trans_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.trans_month',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.update_time',
  `order_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.order_type',
  `sub_customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.sub_customer_name',
  `sub_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.sub_customer_id',
  `offer_name` varchar(256) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.offer_name',
  `offer_quantity_ordered` int(8) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.offer_quantity_ordered',
  `offer_quantity_issued` int(8) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.offer_quantity_issued',
  `offer_unit_price` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.offer_unit_price',
  `total_offer_amount_excl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.total_offer_amount_excl_gst',
  `total_offer_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.total_offer_gst_amount',
  `total_offer_amount_incl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.total_offer_amount_incl_gst',
  `offer_commission_amount_excl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.offer_commission_amount_excl_gst',
  `offer_commission_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.offer_commission_gst_amount',
  `offer_commission_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.offer_commission_amount_inc_gst',
  `settlement_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.settlement_type',
  `payment_reference_id` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.payment_reference_id',
  `invoice_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.invoice_no',
  `created_by` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.created_by',
  `user_role_for_created` varchar(1000) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.user_role_for_created',
  `process_by` varchar(32) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.process_by',
  `user_role_for_process` varchar(1000) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.user_role_for_process',
  `ta_reference_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.ta_reference_no',
  `theme_park_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.theme_park_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.pams_customer_id',
  `trans_time` datetime COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.trans_time',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_attractions_sales_ta.gst_rate',
  PRIMARY KEY (`id`, `trans_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_AttractionsSalesReport_ta 出湖表（_mf）';


-- G003  bmereport.report_ta_ar_account_balance_detail_mf
-- ---------------------------------------------------------------------------
-- key      : G003
-- job      : pams_report_BalanceDetailReportAR
-- layer    : export
-- target   : bmereport.report_ta_ar_account_balance_detail_mf
-- source   : 湖内 parms.gold_report_bmereport_report_ta_ar_account_balance_detail
-- columns  : 33  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_ta_ar_account_balance_detail_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.transaction_month',
  `category_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.category_type',
  `category_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.category_name',
  `customer_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.customer_group',
  `customer_group_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.customer_group_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.customer_name',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.people_soft_customer_id',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.pams_customer_id',
  `transaction_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.transaction_type',
  `invoice_date` datetime COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.invoice_date',
  `invoice_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.invoice_number',
  `pams_order_no` varchar(512) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.pams_order_no',
  `invoice_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.invoice_amount_exc_gst',
  `invoice_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.invoice_gst_amount',
  `invoice_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.invoice_amount_inc_gst',
  `ta_reference_no` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.ta_reference_no',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.update_time',
  `commission_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.commission_amount_exc_gst',
  `commission_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.commission_gst_amount',
  `commission_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.commission_amount_inc_gst',
  `opening_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.opening_balance',
  `payment` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.payment',
  `closing_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.closing_balance',
  `threshold` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.threshold',
  `credit_limit` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.credit_limit',
  `sales_update` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.sales_update',
  `account_book_flow_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.account_book_flow_id',
  `relation_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.relation_no',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail.gst_rate',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BalanceDetailReportAR 出湖表（_mf）';


-- G004  bmereport.report_ta_ar_account_balance_detail_ta_mf
-- ---------------------------------------------------------------------------
-- key      : G004
-- job      : pams_report_BalanceDetailReportAR_TA
-- layer    : export
-- target   : bmereport.report_ta_ar_account_balance_detail_ta_mf
-- source   : 湖内 parms.gold_report_bmereport_report_ta_ar_account_balance_detail_ta
-- columns  : 28  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_ta_ar_account_balance_detail_ta_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.transaction_month',
  `transaction_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.transaction_type',
  `invoice_date` datetime COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.invoice_date',
  `invoice_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.invoice_number',
  `pams_order_no` varchar(512) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.pams_order_no',
  `invoice_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.invoice_amount_exc_gst',
  `invoice_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.invoice_gst_amount',
  `invoice_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.invoice_amount_inc_gst',
  `ta_reference_no` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.ta_reference_no',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.update_time',
  `commission_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.commission_amount_exc_gst',
  `commission_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.commission_gst_amount',
  `commission_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.commission_amount_inc_gst',
  `opening_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.opening_balance',
  `payment` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.payment',
  `closing_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.closing_balance',
  `threshold` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.threshold',
  `credit_limit` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.credit_limit',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.pams_customer_id',
  `sales_update` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.sales_update',
  `account_book_flow_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.account_book_flow_id',
  `relation_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.relation_no',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_detail_ta.gst_rate',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BalanceDetailReportAR_TA 出湖表（_mf）';


-- G005  bmereport.report_ta_ewallet_account_balance_detail_mf
-- ---------------------------------------------------------------------------
-- key      : G005
-- job      : pams_report_BalanceDetailReportEW
-- layer    : export
-- target   : bmereport.report_ta_ewallet_account_balance_detail_mf
-- source   : 湖内 parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail
-- columns  : 37  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_ta_ewallet_account_balance_detail_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.transaction_month',
  `category_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.category_type',
  `category_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.category_name',
  `customer_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.customer_group',
  `customer_group_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.customer_group_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.customer_name',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.people_soft_customer_id',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.pams_customer_id',
  `galaxy_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.galaxy_customer_id',
  `transaction_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.transaction_type',
  `invoice_date` datetime COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.invoice_date',
  `invoice_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.invoice_number',
  `pams_order_no` varchar(512) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.pams_order_no',
  `galaxy_order_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.galaxy_order_no',
  `invoice_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.invoice_amount_exc_gst',
  `invoice_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.invoice_gst_amount',
  `invoice_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.invoice_amount_inc_gst',
  `ta_reference_no` varchar(1024) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.ta_reference_no',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.update_time',
  `commission_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.commission_amount_exc_gst',
  `commission_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.commission_gst_amount',
  `commission_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.commission_amount_inc_gst',
  `closing_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.closing_balance',
  `threshold` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.threshold',
  `opening_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.opening_balance',
  `account_book_flow_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.account_book_flow_id',
  `tax_invoice_or_credit_note_no` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.tax_invoice_or_credit_note_no',
  `admin_fee_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.admin_fee_exc_gst',
  `admin_fee_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.admin_fee_gst',
  `admin_fee_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.admin_fee_inc_gst',
  `trans_time` datetime COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.trans_time',
  `relation_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.relation_no',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail.gst_rate',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BalanceDetailReportEW 出湖表（_mf）';


-- G006  bmereport.report_ta_ewallet_account_balance_detail_ta_mf
-- ---------------------------------------------------------------------------
-- key      : G006
-- job      : pams_report_BalanceDetailReportEW_TA
-- layer    : export
-- target   : bmereport.report_ta_ewallet_account_balance_detail_ta_mf
-- source   : 湖内 parms.gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta
-- columns  : 31  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_ta_ewallet_account_balance_detail_ta_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.transaction_month',
  `transaction_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.transaction_type',
  `invoice_date` datetime COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.invoice_date',
  `invoice_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.invoice_number',
  `pams_order_no` varchar(512) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.pams_order_no',
  `galaxy_order_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.galaxy_order_no',
  `invoice_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.invoice_amount_exc_gst',
  `invoice_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.invoice_gst_amount',
  `invoice_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.invoice_amount_inc_gst',
  `ta_reference_no` varchar(1024) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.ta_reference_no',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.update_time',
  `commission_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.commission_amount_exc_gst',
  `commission_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.commission_gst_amount',
  `commission_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.commission_amount_inc_gst',
  `closing_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.closing_balance',
  `threshold` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.threshold',
  `opening_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.opening_balance',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.pams_customer_id',
  `account_book_flow_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.account_book_flow_id',
  `tax_invoice_or_credit_note_no` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.tax_invoice_or_credit_note_no',
  `admin_fee_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.admin_fee_exc_gst',
  `admin_fee_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.admin_fee_gst',
  `admin_fee_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.admin_fee_inc_gst',
  `trans_time` datetime COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.trans_time',
  `relation_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.relation_no',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_detail_ta.gst_rate',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BalanceDetailReportEW_TA 出湖表（_mf）';


-- G007  bmereport.report_ta_ar_account_balance_summary_mf
-- ---------------------------------------------------------------------------
-- key      : G007
-- job      : pams_report_BalanceSummaryReportAR
-- layer    : export
-- target   : bmereport.report_ta_ar_account_balance_summary_mf
-- source   : 湖内 parms.gold_report_bmereport_report_ta_ar_account_balance_summary
-- columns  : 20  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_ta_ar_account_balance_summary_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.transaction_month',
  `category_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.category_type',
  `category_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.category_name',
  `customer_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.customer_group',
  `customer_group_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.customer_group_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.customer_name',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.people_soft_customer_id',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.pams_customer_id',
  `opening_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.opening_balance',
  `payment` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.payment',
  `utilized_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.utilized_amount',
  `closing_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.closing_balance',
  `threshold` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.threshold',
  `credit_limit` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.credit_limit',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.update_time',
  `sales_update` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary.sales_update',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BalanceSummaryReportAR 出湖表（_mf）';


-- G008  bmereport.report_ta_ar_account_balance_summary_ta_mf
-- ---------------------------------------------------------------------------
-- key      : G008
-- job      : pams_report_BalanceSummaryReportAR_TA
-- layer    : export
-- target   : bmereport.report_ta_ar_account_balance_summary_ta_mf
-- source   : 湖内 parms.gold_report_bmereport_report_ta_ar_account_balance_summary_ta
-- columns  : 14  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_ta_ar_account_balance_summary_ta_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.transaction_month',
  `opening_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.opening_balance',
  `payment` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.payment',
  `utilized_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.utilized_amount',
  `closing_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.closing_balance',
  `credit_limit` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.credit_limit',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.update_time',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.pams_customer_id',
  `sales_update` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ar_account_balance_summary_ta.sales_update',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BalanceSummaryReportAR_TA 出湖表（_mf）';


-- G009  bmereport.report_ta_ewallet_account_balance_summary_mf
-- ---------------------------------------------------------------------------
-- key      : G009
-- job      : pams_report_BalanceSummaryReportEW
-- layer    : export
-- target   : bmereport.report_ta_ewallet_account_balance_summary_mf
-- source   : 湖内 parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary
-- columns  : 18  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_ta_ewallet_account_balance_summary_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.transaction_month',
  `category_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.category_type',
  `category_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.category_name',
  `customer_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.customer_group',
  `customer_group_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.customer_group_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.customer_name',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.people_soft_customer_id',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.pams_customer_id',
  `opening_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.opening_balance',
  `payment` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.payment',
  `utilized_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.utilized_amount',
  `closing_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.closing_balance',
  `threshold` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.threshold',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary.update_time',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BalanceSummaryReportEW 出湖表（_mf）';


-- G010  bmereport.report_ta_ewallet_account_balance_summary_ta_mf
-- ---------------------------------------------------------------------------
-- key      : G010
-- job      : pams_report_BalanceSummaryReportEW_TA
-- layer    : export
-- target   : bmereport.report_ta_ewallet_account_balance_summary_ta_mf
-- source   : 湖内 parms.gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta
-- columns  : 13  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_ta_ewallet_account_balance_summary_ta_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.transaction_month',
  `opening_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.opening_balance',
  `payment` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.payment',
  `utilized_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.utilized_amount',
  `closing_balance` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.closing_balance',
  `threshold` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.threshold',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.update_time',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_ta_ewallet_account_balance_summary_ta.pams_customer_id',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BalanceSummaryReportEW_TA 出湖表（_mf）';


-- G011  bmereport.report_buyer_created_tax_invoice_mf
-- ---------------------------------------------------------------------------
-- key      : G011
-- job      : pams_report_BuyerCreatedTaxInvoiceReport
-- layer    : export
-- target   : bmereport.report_buyer_created_tax_invoice_mf
-- source   : 湖内 parms.gold_report_bmereport_report_buyer_created_tax_invoice
-- columns  : 23  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_buyer_created_tax_invoice_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.id',
  `type` varchar(32) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.type',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.pams_customer_id',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.people_soft_customer_id',
  `galaxy_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.galaxy_customer_id',
  `bci_tax_invoice_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.bci_tax_invoice_date',
  `bci_tax_invoice_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.bci_tax_invoice_month',
  `bci_tax_invoice_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.bci_tax_invoice_number',
  `pcc_date` datetime COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.pcc_date',
  `pcc_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.pcc_number',
  `gst_indicator` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.gst_indicator',
  `gst_code` varchar(64) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.gst_code',
  `total_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.total_amount_exc_gst',
  `total_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.total_gst_amount',
  `total_amount_inc_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.total_amount_inc_amount',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.update_time',
  `tax_invoice_or_credit_note_no` varchar(128) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.tax_invoice_or_credit_note_no',
  `tax_invoice_or_credit_note_date` datetime COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.tax_invoice_or_credit_note_date',
  `relation_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.relation_no',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_buyer_created_tax_invoice.gst_rate',
  PRIMARY KEY (`id`, `bci_tax_invoice_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_BuyerCreatedTaxInvoiceReport 出湖表（_mf）';


-- G012  bmereport.report_detail_transaction_mf
-- ---------------------------------------------------------------------------
-- key      : G012
-- job      : pams_report_DetailedTransactionReport
-- layer    : export
-- target   : bmereport.report_detail_transaction_mf
-- source   : 湖内 parms.gold_report_bmereport_report_detail_transaction
-- columns  : 40  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_detail_transaction_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_detail_transaction.id',
  `transaction_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_detail_transaction.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_detail_transaction.transaction_month',
  `invoice_date` datetime COMMENT 'gold gold_report_bmereport_report_detail_transaction.invoice_date',
  `transaction_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.transaction_type',
  `category_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.category_type',
  `category_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.category_name',
  `customer_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.customer_group',
  `customer_group_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.customer_group_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_detail_transaction.customer_name',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.people_soft_customer_id',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.pams_customer_id',
  `galaxy_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.galaxy_customer_id',
  `invoice_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.invoice_no',
  `pams_order_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.pams_order_no',
  `invoice_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.invoice_amount_exc_gst',
  `gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.gst_amount',
  `invoice_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.invoice_amount_inc_gst',
  `currency` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.currency',
  `ta_reference_no` varchar(1024) COMMENT 'gold gold_report_bmereport_report_detail_transaction.ta_reference_no',
  `fixed_comm_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.fixed_comm_exc_gst',
  `fixed_comm_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.fixed_comm_inc_gst',
  `fixed_comm_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.fixed_comm_gst_amount',
  `payment_reference_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_detail_transaction.payment_reference_id',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_detail_transaction.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_detail_transaction.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_detail_transaction.update_time',
  `commission_discounted_name` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.commission_discounted_name',
  `cc_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.cc_type',
  `bci_pcc_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.bci_pcc_no',
  `payment_mode` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.payment_mode',
  `account_book_flow_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_detail_transaction.account_book_flow_id',
  `ccp` varchar(128) COMMENT 'gold gold_report_bmereport_report_detail_transaction.ccp',
  `tax_invoice_or_credit_note_no` varchar(128) COMMENT 'gold gold_report_bmereport_report_detail_transaction.tax_invoice_or_credit_note_no',
  `admin_fee_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.admin_fee_exc_gst',
  `admin_fee_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.admin_fee_gst',
  `admin_fee_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_detail_transaction.admin_fee_inc_gst',
  `trans_time` datetime COMMENT 'gold gold_report_bmereport_report_detail_transaction.trans_time',
  `relation_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_detail_transaction.relation_no',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_detail_transaction.gst_rate',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_DetailedTransactionReport 出湖表（_mf）';


-- G013  bmereport.report_fixed_commission_mf
-- ---------------------------------------------------------------------------
-- key      : G013
-- job      : pams_report_FixedCommissionReport_rws
-- layer    : export
-- target   : bmereport.report_fixed_commission_mf
-- source   : 湖内 parms.gold_report_bmereport_report_fixed_commission
-- columns  : 69  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_fixed_commission_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_fixed_commission.id',
  `source` varchar(32) COMMENT 'gold gold_report_bmereport_report_fixed_commission.source',
  `transaction_date` datetime COMMENT 'gold gold_report_bmereport_report_fixed_commission.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_fixed_commission.transaction_month',
  `country_of_residence` varchar(128) COMMENT 'gold gold_report_bmereport_report_fixed_commission.country_of_residence',
  `category_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.category_type',
  `category_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.category_name',
  `customer_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.customer_group',
  `customer_group_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.customer_group_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_fixed_commission.customer_name',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.people_soft_customer_id',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.pams_customer_id',
  `galaxy_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.galaxy_customer_id',
  `gst_indicator` char(1) COMMENT 'gold gold_report_bmereport_report_fixed_commission.gst_indicator',
  `commissionable_ta` char(1) COMMENT 'gold gold_report_bmereport_report_fixed_commission.commissionable_ta',
  `pams_booking_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.pams_booking_id',
  `galaxy_order_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.galaxy_order_id',
  `attraction` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.attraction',
  `confirmation_commission_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.confirmation_commission_no',
  `bci_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.bci_no',
  `pcc_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.pcc_no',
  `plu` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.plu',
  `plu_description` varchar(512) COMMENT 'gold gold_report_bmereport_report_fixed_commission.plu_description',
  `offer_code` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.offer_code',
  `item_description` text COMMENT 'gold gold_report_bmereport_report_fixed_commission.item_description',
  `age_group` varchar(10) COMMENT 'gold gold_report_bmereport_report_fixed_commission.age_group',
  `invoice_amount_excl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.invoice_amount_excl_gst',
  `gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.gst_amount',
  `invoice_amount_incl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.invoice_amount_incl_gst',
  `ticket_validity_start_date` datetime COMMENT 'gold gold_report_bmereport_report_fixed_commission.ticket_validity_start_date',
  `ticket_quantity` int(8) COMMENT 'gold gold_report_bmereport_report_fixed_commission.ticket_quantity',
  `commission_amount_excl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.commission_amount_excl_gst',
  `commission_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.commission_gst_amount',
  `commission_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.commission_amount_inc_gst',
  `commission_payment_date` datetime COMMENT 'gold gold_report_bmereport_report_fixed_commission.commission_payment_date',
  `commission_payment_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.commission_payment_id',
  `commission_payment_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.commission_payment_type',
  `payment_mode` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.payment_mode',
  `payment_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.payment_amount',
  `payment_amount_per_ticket` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.payment_amount_per_ticket',
  `commission_rate_per_ticket_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.commission_rate_per_ticket_inc_gst',
  `commission_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.commission_type',
  `commission_speed_type_key` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.commission_speed_type_key',
  `gst_speed_type_key` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.gst_speed_type_key',
  `theme_park` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.theme_park',
  `account_book_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_fixed_commission.account_book_id',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_fixed_commission.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_fixed_commission.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_fixed_commission.update_time',
  `sub_customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_fixed_commission.sub_customer_name',
  `sub_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission.sub_customer_id',
  `offer_name` varchar(256) COMMENT 'gold gold_report_bmereport_report_fixed_commission.offer_name',
  `total_amount_excl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.total_amount_excl_gst',
  `total_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.total_gst_amount',
  `total_amount_incl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.total_amount_incl_gst',
  `order_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_fixed_commission.order_type',
  `order_status` varchar(32) COMMENT 'gold gold_report_bmereport_report_fixed_commission.order_status',
  `offer_quantity` int(8) COMMENT 'gold gold_report_bmereport_report_fixed_commission.offer_quantity',
  `offer_commission_amount_excl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.offer_commission_amount_excl_gst',
  `offer_commission_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.offer_commission_gst_amount',
  `offer_commission_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.offer_commission_amount_inc_gst',
  `payment_amount_by_plu` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.payment_amount_by_plu',
  `offer_price` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.offer_price',
  `commission_rate_per_offer_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission.commission_rate_per_offer_inc_gst',
  `theme_park_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_fixed_commission.theme_park_name',
  `invoice_no` varchar(128) COMMENT 'gold gold_report_bmereport_report_fixed_commission.invoice_no',
  `order_date` datetime COMMENT 'gold gold_report_bmereport_report_fixed_commission.order_date',
  `relation_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_fixed_commission.relation_no',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_fixed_commission.gst_rate',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_FixedCommissionReport_rws 出湖表（_mf）';


-- G014  bmereport.report_fixed_commission_ta_mf
-- ---------------------------------------------------------------------------
-- key      : G014
-- job      : pams_report_FixedCommissionReport_ta
-- layer    : export
-- target   : bmereport.report_fixed_commission_ta_mf
-- source   : 湖内 parms.gold_report_bmereport_report_fixed_commission_ta
-- columns  : 45  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_fixed_commission_ta_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.id',
  `source` varchar(32) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.source',
  `transaction_date` datetime COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.transaction_date',
  `transaction_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.transaction_month',
  `pams_booking_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.pams_booking_id',
  `galaxy_order_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.galaxy_order_id',
  `attraction` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.attraction',
  `confirmation_commission_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.confirmation_commission_no',
  `bci_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.bci_no',
  `pcc_no` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.pcc_no',
  `offer_code` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.offer_code',
  `age_group` varchar(10) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.age_group',
  `invoice_amount_excl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.invoice_amount_excl_gst',
  `gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.gst_amount',
  `invoice_amount_incl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.invoice_amount_incl_gst',
  `ticket_validity_start_date` datetime COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.ticket_validity_start_date',
  `commission_payment_date` datetime COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.commission_payment_date',
  `commission_payment_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.commission_payment_id',
  `commission_payment_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.commission_payment_type',
  `payment_mode` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.payment_mode',
  `payment_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.payment_amount',
  `commission_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.commission_type',
  `commission_speed_type_key` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.commission_speed_type_key',
  `gst_speed_type_key` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.gst_speed_type_key',
  `theme_park` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.theme_park',
  `account_book_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.account_book_id',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.update_time',
  `offer_name` varchar(256) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.offer_name',
  `order_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.order_type',
  `order_status` varchar(32) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.order_status',
  `offer_quantity` int(8) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.offer_quantity',
  `offer_commission_amount_excl_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.offer_commission_amount_excl_gst',
  `offer_commission_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.offer_commission_gst_amount',
  `offer_commission_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.offer_commission_amount_inc_gst',
  `offer_price` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.offer_price',
  `commission_rate_per_offer_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.commission_rate_per_offer_inc_gst',
  `theme_park_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.theme_park_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.pams_customer_id',
  `invoice_no` varchar(128) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.invoice_no',
  `order_date` datetime COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.order_date',
  `relation_no` varchar(32) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.relation_no',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_fixed_commission_ta.gst_rate',
  PRIMARY KEY (`id`, `transaction_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_FixedCommissionReport_ta 出湖表（_mf）';


-- G015  bmereport.report_tax_invoice_mf
-- ---------------------------------------------------------------------------
-- key      : G015
-- job      : pams_report_TaxInvoiceListingReport
-- layer    : export
-- target   : bmereport.report_tax_invoice_mf
-- source   : 湖内 parms.gold_report_bmereport_report_tax_invoice
-- columns  : 30  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_tax_invoice_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_tax_invoice.id',
  `type` varchar(32) COMMENT 'gold gold_report_bmereport_report_tax_invoice.type',
  `category_type` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.category_type',
  `category_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.category_name',
  `customer_group` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.customer_group',
  `customer_group_name` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.customer_group_name',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_tax_invoice.customer_name',
  `people_soft_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.people_soft_customer_id',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.pams_customer_id',
  `galaxy_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.galaxy_customer_id',
  `invoice_date` datetime COMMENT 'gold gold_report_bmereport_report_tax_invoice.invoice_date',
  `invoice_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.invoice_number',
  `item_description` text COMMENT 'gold gold_report_bmereport_report_tax_invoice.item_description',
  `gst_code` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.gst_code',
  `invoice_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.invoice_amount_exc_gst',
  `gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.gst_amount',
  `invoice_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.invoice_amount_inc_gst',
  `payment_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice.payment_date',
  `payment_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice.payment_month',
  `payment_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_tax_invoice.payment_type',
  `payment_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.payment_id',
  `payment_reference_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice.payment_reference_id',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_tax_invoice.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice.update_time',
  `incentive_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.incentive_amount_exc_gst',
  `incentive_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.incentive_gst_amount',
  `incentive_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice.incentive_amount_inc_gst',
  `account_book_flow_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_tax_invoice.account_book_flow_id',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_tax_invoice.gst_rate',
  PRIMARY KEY (`id`, `payment_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_TaxInvoiceListingReport 出湖表（_mf）';


-- G016  bmereport.report_tax_invoice_ta_mf
-- ---------------------------------------------------------------------------
-- key      : G016
-- job      : pams_report_TaxInvoiceListingReport_TA
-- layer    : export
-- target   : bmereport.report_tax_invoice_ta_mf
-- source   : 湖内 parms.gold_report_bmereport_report_tax_invoice_ta
-- columns  : 24  (类型取契约，不照抄 UAT DDL —— 见 known-issues KI-01)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bmereport`.`report_tax_invoice_ta_mf` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.id',
  `invoice_date` datetime COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.invoice_date',
  `invoice_number` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.invoice_number',
  `invoice_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.invoice_amount_exc_gst',
  `gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.gst_amount',
  `invoice_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.invoice_amount_inc_gst',
  `payment_date` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.payment_date',
  `payment_month` int(6) NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.payment_month',
  `payment_type` varchar(32) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.payment_type',
  `payment_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.payment_id',
  `payment_reference_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.payment_reference_id',
  `main_ta_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.main_ta_id',
  `create_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.create_time',
  `update_time` datetime NOT NULL COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.update_time',
  `customer_name` varchar(128) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.customer_name',
  `pams_customer_id` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.pams_customer_id',
  `type` varchar(32) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.type',
  `item_description` text COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.item_description',
  `gst_code` varchar(64) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.gst_code',
  `incentive_amount_exc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.incentive_amount_exc_gst',
  `incentive_gst_amount` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.incentive_gst_amount',
  `incentive_amount_inc_gst` decimal(20,2) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.incentive_amount_inc_gst',
  `account_book_flow_id` bigint(12) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.account_book_flow_id',
  `gst_rate` varchar(10) COMMENT 'gold gold_report_bmereport_report_tax_invoice_ta.gst_rate',
  PRIMARY KEY (`id`, `payment_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='pams_report_TaxInvoiceListingReport_TA 出湖表（_mf）';


-- 校验：应返回 16 行
SELECT table_name FROM information_schema.tables
WHERE table_schema = 'bmereport'
  AND table_name LIKE '%\_mf'
ORDER BY table_name;
