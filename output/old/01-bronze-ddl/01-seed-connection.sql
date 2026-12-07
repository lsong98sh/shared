-- 连接表种子数据：只填 logical_db → physical_db / host 的对应关系。
-- 密码不在表里，只记 Key Vault 的 secret 名（作业运行期 getSecret 取）。
-- 幂等：先删后插，重复执行安全。

DELETE FROM framework.t_connection;

INSERT INTO framework.t_connection VALUES ('sit', 'agent', 'rwsdb_sit_agent', '10.243.110.87', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-agent', 'useSSL=true&serverTimezone=Asia/Singapore', true);
INSERT INTO framework.t_connection VALUES ('sit', 'payment', 'bmepaymentsit', '10.248.194.55', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-payment', 'useSSL=true&serverTimezone=Asia/Singapore', true);
INSERT INTO framework.t_connection VALUES ('sit', 'product', 'bme-product-migration-test', '10.248.194.55', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-product', 'useSSL=true&serverTimezone=Asia/Singapore', true);
INSERT INTO framework.t_connection VALUES ('sit', 'report', 'bmereport', '10.248.194.55', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-report', 'useSSL=true&serverTimezone=Asia/Singapore', true);
INSERT INTO framework.t_connection VALUES ('sit', 'transaction', 'bme-transaction-migration-test', '10.248.194.55', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-transaction', 'useSSL=true&serverTimezone=Asia/Singapore', true);
INSERT INTO framework.t_connection VALUES ('sit', 'user', 'rwsdb_sit_user', '10.243.110.87', 3306, 'mysqladmin', 'kv-pams-sit', 'kv-mysql-sit-user', 'useSSL=true&serverTimezone=Asia/Singapore', true);
