CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_asyn_task] (
    [id]          BIGINT         NULL,
    [status]      VARCHAR (8000) NULL,
    [reason]      VARCHAR (8000) NULL,
    [task_type]   VARCHAR (8000) NULL,
    [param]       VARCHAR (8000) NULL,
    [result]      VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL
);


GO