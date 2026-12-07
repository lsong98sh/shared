-- ---------------------------------------------------------------------------
-- key      : S814
-- job      : pams_reports_fixed_commission_3.1
-- layer    : gold
-- target   : parms.gold_report_bmereport_report_fixed_commission_ta
-- source   : MySQL 契约 bmereport.report_fixed_commission_ta  (45 列)
-- consumed by: pams_report_FixedCommissionReport_ta（出湖作业，见 08-export-jobs）
-- note     : 列名列序与 MySQL 契约逐字一致；无 PK / 无自增（Delta 不强制）
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.gold_report_bmereport_report_fixed_commission_ta (
  `id` BIGINT COMMENT '契约类型 bigint(20)',
  `source` STRING COMMENT '契约类型 varchar(32)',
  `transaction_date` TIMESTAMP COMMENT '契约类型 datetime',
  `transaction_month` INT COMMENT '契约类型 int(6)',
  `pams_booking_id` STRING COMMENT '契约类型 varchar(64)',
  `galaxy_order_id` STRING COMMENT '契约类型 varchar(64)',
  `attraction` STRING COMMENT '契约类型 varchar(64)',
  `confirmation_commission_no` STRING COMMENT '契约类型 varchar(64)',
  `bci_no` STRING COMMENT '契约类型 varchar(64)',
  `pcc_no` STRING COMMENT '契约类型 varchar(64)',
  `offer_code` STRING COMMENT '契约类型 varchar(64)',
  `age_group` STRING COMMENT '契约类型 varchar(10)',
  `invoice_amount_excl_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `invoice_amount_incl_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `ticket_validity_start_date` TIMESTAMP COMMENT '契约类型 datetime',
  `commission_payment_date` TIMESTAMP COMMENT '契约类型 datetime',
  `commission_payment_id` STRING COMMENT '契约类型 varchar(64)',
  `commission_payment_type` STRING COMMENT '契约类型 varchar(64)',
  `payment_mode` STRING COMMENT '契约类型 varchar(64)',
  `payment_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `commission_type` STRING COMMENT '契约类型 varchar(64)',
  `commission_speed_type_key` STRING COMMENT '契约类型 varchar(64)',
  `gst_speed_type_key` STRING COMMENT '契约类型 varchar(64)',
  `theme_park` STRING COMMENT '契约类型 varchar(64)',
  `account_book_id` BIGINT COMMENT '契约类型 bigint(12)',
  `main_ta_id` BIGINT COMMENT '契约类型 bigint(12)',
  `create_time` TIMESTAMP COMMENT '契约类型 datetime',
  `update_time` TIMESTAMP COMMENT '契约类型 datetime',
  `offer_name` STRING COMMENT '契约类型 varchar(256)',
  `order_type` STRING COMMENT '契约类型 varchar(32)',
  `order_status` STRING COMMENT '契约类型 varchar(32)',
  `offer_quantity` INT COMMENT '契约类型 int(8)',
  `offer_commission_amount_excl_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `offer_commission_gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `offer_commission_amount_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `offer_price` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `commission_rate_per_offer_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `theme_park_name` STRING COMMENT '契约类型 varchar(128)',
  `customer_name` STRING COMMENT '契约类型 varchar(128)',
  `pams_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `invoice_no` STRING COMMENT '契约类型 varchar(128)',
  `order_date` TIMESTAMP COMMENT '契约类型 datetime',
  `relation_no` STRING COMMENT '契约类型 varchar(32)',
  `gst_rate` STRING COMMENT '契约类型 varchar(10)'
) USING DELTA
COMMENT 'pams_report_FixedCommissionReport_ta -> bmereport.report_fixed_commission_ta_mf'
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
