-- ---------------------------------------------------------------------------
-- key      : G018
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
