CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_pod_monitor] (
    [id]              BIGINT         NULL,
    [pod_ip]          VARCHAR (8000) NULL,
    [pod_token]       VARCHAR (8000) NULL,
    [pod_life_status] INT            NULL,
    [monitor_times]   INT            NULL,
    [create_time]     DATETIME2 (6)  NULL,
    [update_time]     DATETIME2 (6)  NULL
);


GO