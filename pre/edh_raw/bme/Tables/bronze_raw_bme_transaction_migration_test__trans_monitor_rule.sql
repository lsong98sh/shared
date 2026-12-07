CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_monitor_rule] (
    [id]          BIGINT         NULL,
    [rule_type]   INT            NULL,
    [rule_name]   VARCHAR (8000) NULL,
    [rule_status] INT            NULL,
    [rule_param]  VARCHAR (8000) NULL,
    [rule_seq]    INT            NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL
);


GO