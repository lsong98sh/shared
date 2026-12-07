CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_order_monitor] (
    [id]                   BIGINT         NULL,
    [order_no]             VARCHAR (8000) NULL,
    [current_node_step]    INT            NULL,
    [current_node_context] VARCHAR (8000) NULL,
    [monitor_status]       INT            NULL,
    [monitor_weight]       INT            NULL,
    [activity_level]       INT            NULL,
    [pod_id]               BIGINT         NULL,
    [rule_type]            INT            NULL,
    [create_time]          DATETIME2 (6)  NULL,
    [update_time]          DATETIME2 (6)  NULL
);


GO