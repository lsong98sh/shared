-- ---------------------------------------------------------------------------
-- key      : B013
-- job      : dtp_pams_agent_agent_commission_order_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : legacy
-- target   : parms.bronze_raw_agent_agent_commission_order
-- source   : logical_db=agent  mysql_table=agent_commission_order
-- columns  : 12
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `ID` AS `id`,
       `order_no` AS `order_no`,
       `order_payment_type` AS `order_payment_type`,
       `usage_scope` AS `usage_scope`,
       `order_time` AS `order_time`,
       `order_status` AS `order_status`,
       `order_status_time` AS `order_status_time`,
       `commission_status` AS `commission_status`,
       `commission_status_time` AS `commission_status_time`,
       `create_time` AS `create_time`,
       `agent_id` AS `agent_id`,
       `transaction_no` AS `transaction_no`
FROM `agent_commission_order`;
