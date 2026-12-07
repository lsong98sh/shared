Create Table
agent_order_invoice_mapping  CREATE TABLE `agent_order_invoice_mapping` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `order_no` varchar(100) NOT NULL,
  `invoice_type` varchar(50) NOT NULL COMMENT 'COMMISSION/FLIP_TOPUP',
  `invoice_no` varchar(100) NOT NULL,
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_invoice_no` (`invoice_no`),
  KEY `idx_order_type` (`order_no`,`invoice_type`)
) ENGINE=InnoDB AUTO_INCREMENT=506 DEFAULT CHARSET=utf8