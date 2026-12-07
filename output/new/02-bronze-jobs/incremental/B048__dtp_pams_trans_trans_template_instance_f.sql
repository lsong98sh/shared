-- ---------------------------------------------------------------------------
-- key      : B048
-- job      : dtp_pams_trans_trans_template_instance_f
-- layer    : bronze / 列快照（不执行；用于 audit_bronze_schema_drift 比对）
-- variant  : new
-- target   : bme.bronze_raw_transaction_trans_template_instance
-- source   : logical_db=transaction  mysql_table=trans_template_instance
-- columns  : 10
-- note     : 作业实际用 SELECT *（规范 R-3.1），本文件只固定期望列集
-- ---------------------------------------------------------------------------
SELECT
       `instance_id` AS `instance_id`,
       `order_no` AS `order_no`,
       `tpl_id` AS `tpl_id`,
       `node_step` AS `node_step`,
       `exec_result` AS `exec_result`,
       `exec_message` AS `exec_message`,
       `trans_month` AS `trans_month`,
       `create_time` AS `create_time`,
       `rollback_status` AS `rollback_status`,
       `update_time` AS `update_time`
FROM `trans_template_instance`;
