-- ---------------------------------------------------------------------------
-- key      : B008
-- job      : dtp_pams_agent_agent_commission_fee_commodity_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_fee_commodity
-- source   : logical_db=agent  mysql_table=agent_commission_fee_commodity
-- columns  : 14
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `fee_id` AS `fee_id`,
       `tpl_id` AS `tpl_id`,
       `commission_type` AS `commission_type`,
       `commission_fee_amount` AS `commission_fee_amount`,
       `commission_tax_amount` AS `commission_tax_amount`,
       `order_no` AS `order_no`,
       `commodity_type` AS `commodity_type`,
       `commodity_spec_id` AS `commodity_spec_id`,
       `commodity_inst_id` AS `commodity_inst_id`,
       `commodity_fee_amount` AS `commodity_fee_amount`,
       `attendance_number` AS `attendance_number`,
       `commodity_catalog_id` AS `commodity_catalog_id`,
       `COMMISSION_GST_AMOUNT` AS `commission_gst_amount`
FROM `agent_commission_fee_commodity`;
