BME UAT — Azure MySQL 8.4 建库建表包

范围：8 个数据库，394 张表。

bmeportalreact：54 张表
bmereportuat：89 张表
formdb：5 张表
paymentdb：16 张表
productdb_new：148 张表
rwsdb_uat_payment_link：4 张表
schedulerdb：8 张表
transactiondb_new：70 张表

建库建表脚本：BME-UAT-MySQL84-pre-full-load-schema-20261113.sql
完整数据库及表清单：BME-UAT-database-table-list.csv

用途：在对应系统的 Azure UAT MySQL Flexible Server 8.4 空目标库中，于 DTS Full Load 前执行。
内容来自 2026-11-03 合并版，已包含 2026-10-30 补充定义；本次仅按系统拆分，数据库名称、表定义及会话设置保持原样。
保留建表语句原有的内联键；不包含后置索引/外键脚本、数据、函数、存储过程、视图、触发器、账号及授权。
执行前由 DBA 确认目标实例及空库状态，sql_require_primary_key=OFF，以允许包内无主键表。
使用 mysql 客户端 --binary-mode --show-warnings，遇错停止，不使用 --force。
DTS 使用 Full Data Synchronization 和 Incremental Data Synchronization，关闭 Schema Synchronization。
本包为非幂等建库建表脚本，不可直接用于已存在的库表。
本次已校验拆分完整性和内容一致性，未连接数据库，未执行 Azure MySQL 8.4 装载验证。
