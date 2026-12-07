CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_api_retry_task] (
    [id]            BIGINT         NULL,
    [type]          VARCHAR (8000) NULL,
    [order_no]      VARCHAR (8000) NULL,
    [max_times]     BIGINT         NULL,
    [retried_times] BIGINT         NULL,
    [status]        VARCHAR (8000) NULL,
    [result]        VARCHAR (8000) NULL,
    [create_time]   DATETIME2 (6)  NULL,
    [update_time]   DATETIME2 (6)  NULL
);


GO