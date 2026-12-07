-- ---------------------------------------------------------------------------
-- layer    : silver (reference)
-- target   : parms.silver_job_sit_dws_gly_bme_report_ticket_expired
-- readers  : S023
-- source   : rws_ads_prd.dws_gly_bme_report_ticket_expired（32 列）
-- seed     : 从 rws_ads_prd 导出 CSV 后一次性灌入
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_gly_bme_report_ticket_expired (
  `segment` STRING,
  `channel` STRING,
  `ticket_expired_date` STRING,
  `theme_park` STRING,
  `theme_park_name` STRING,
  `channel_name` STRING,
  `segment_name` STRING,
  `access_code` STRING,
  `plu_code` STRING,
  `plu_description` STRING,
  `ticket_type` STRING,
  `age_group` STRING,
  `quantity` BIGINT,
  `item_price` DOUBLE,
  `ticket_price_inc_gst` DOUBLE,
  `ticket_price_exc_gst` DOUBLE,
  `gst_amount` DOUBLE,
  `fixed_comm_inc_gst` DOUBLE,
  `fixed_comm_exc_gst` DOUBLE,
  `total_ticket_price_exc_gst` DOUBLE,
  `total_fixed_comm_exc_gst` DOUBLE,
  `order_no` STRING,
  `day_tickets` DOUBLE,
  `multi_park_tickets` DOUBLE,
  `edu_adm_tickets` DOUBLE,
  `vip_tickets` DOUBLE,
  `hhn_tickets` DOUBLE,
  `others` DOUBLE,
  `create_by` STRING,
  `create_time` STRING,
  `update_by` STRING,
  `update_time` STRING

) USING DELTA
TBLPROPERTIES ('delta.columnMapping.mode' = 'name');
