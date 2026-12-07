-- ---------------------------------------------------------------------------
-- key      : S023
-- job      : pams_reports_attractions_sales_3.2
-- layer    : gold
-- target   : parms.gold_report_bmereport_report_attractions_sales_ta
-- source   : MySQL 契约 bmereport.report_attractions_sales_ta  (56 列)
-- consumed by: pams_report_AttractionsSalesReport_ta（出湖作业，见 08-export-jobs）
-- note     : 列名列序与 MySQL 契约逐字一致；无 PK / 无自增（Delta 不强制）
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.gold_report_bmereport_report_attractions_sales_ta (
  `id` BIGINT COMMENT '契约类型 bigint(20)',
  `source` STRING COMMENT '契约类型 varchar(32)',
  `country_of_residence` STRING COMMENT '契约类型 varchar(128)',
  `pams_booking_id` STRING COMMENT '契约类型 varchar(64)',
  `galaxy_order_id` STRING COMMENT '契约类型 varchar(64)',
  `order_status` STRING COMMENT '契约类型 varchar(32)',
  `order_date` TIMESTAMP COMMENT '契约类型 datetime',
  `order_year` INT COMMENT '契约类型 int(4)',
  `order_month` STRING COMMENT '契约类型 varchar(10)',
  `order_week` STRING COMMENT '契约类型 varchar(10)',
  `order_day` STRING COMMENT '契约类型 varchar(10)',
  `validity_start_date` TIMESTAMP COMMENT '契约类型 datetime',
  `validity_start_year` INT COMMENT '契约类型 int(4)',
  `validity_start_quarter` STRING COMMENT '契约类型 varchar(10)',
  `validity_start_month` STRING COMMENT '契约类型 varchar(10)',
  `validity_start_week` STRING COMMENT '契约类型 varchar(10)',
  `validity_start_day` STRING COMMENT '契约类型 varchar(10)',
  `show_time` TIMESTAMP COMMENT '契约类型 datetime',
  `offer_code` STRING COMMENT '契约类型 varchar(64)',
  `age_group` STRING COMMENT '契约类型 varchar(64)',
  `theme_park` STRING COMMENT '契约类型 varchar(64)',
  `day_admission` STRING COMMENT '契约类型 varchar(64)',
  `ticket_type` STRING COMMENT '契约类型 varchar(32)',
  `payment_mode` STRING COMMENT '契约类型 varchar(32)',
  `delivery_method` STRING COMMENT '契约类型 varchar(32)',
  `payment_date` TIMESTAMP COMMENT '契约类型 datetime',
  `trans_month` INT COMMENT '契约类型 int(6)',
  `main_ta_id` BIGINT COMMENT '契约类型 bigint(12)',
  `create_time` TIMESTAMP COMMENT '契约类型 datetime',
  `update_time` TIMESTAMP COMMENT '契约类型 datetime',
  `order_type` STRING COMMENT '契约类型 varchar(32)',
  `sub_customer_name` STRING COMMENT '契约类型 varchar(128)',
  `sub_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `offer_name` STRING COMMENT '契约类型 varchar(256)',
  `offer_quantity_ordered` INT COMMENT '契约类型 int(8)',
  `offer_quantity_issued` INT COMMENT '契约类型 int(8)',
  `offer_unit_price` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `total_offer_amount_excl_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `total_offer_gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `total_offer_amount_incl_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `offer_commission_amount_excl_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `offer_commission_gst_amount` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `offer_commission_amount_inc_gst` DECIMAL(20,2) COMMENT '契约类型 decimal(20,2)',
  `settlement_type` STRING COMMENT '契约类型 varchar(32)',
  `payment_reference_id` STRING COMMENT '契约类型 varchar(32)',
  `invoice_no` STRING COMMENT '契约类型 varchar(32)',
  `created_by` STRING COMMENT '契约类型 varchar(32)',
  `user_role_for_created` STRING COMMENT '契约类型 varchar(1000)',
  `process_by` STRING COMMENT '契约类型 varchar(32)',
  `user_role_for_process` STRING COMMENT '契约类型 varchar(1000)',
  `ta_reference_no` STRING COMMENT '契约类型 varchar(64)',
  `theme_park_name` STRING COMMENT '契约类型 varchar(128)',
  `customer_name` STRING COMMENT '契约类型 varchar(128)',
  `pams_customer_id` STRING COMMENT '契约类型 varchar(64)',
  `trans_time` TIMESTAMP COMMENT '契约类型 datetime',
  `gst_rate` STRING COMMENT '契约类型 varchar(10)'
) USING DELTA
COMMENT 'pams_report_AttractionsSalesReport_ta -> bmereport.report_attractions_sales_ta_mf'
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
