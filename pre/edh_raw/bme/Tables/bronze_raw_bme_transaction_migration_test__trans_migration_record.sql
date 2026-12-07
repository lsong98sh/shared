CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_migration_record] (
    [id]           BIGINT         NULL,
    [migration_id] BIGINT         NULL,
    [thread_name]  VARCHAR (8000) NULL,
    [table_name]   VARCHAR (8000) NULL,
    [start_id]     VARCHAR (8000) NULL,
    [end_id]       VARCHAR (8000) NULL,
    [count]        BIGINT         NULL,
    [status]       VARCHAR (8000) NULL,
    [finish_time]  DATETIME2 (6)  NULL,
    [create_time]  DATETIME2 (6)  NULL,
    [update_time]  DATETIME2 (6)  NULL
);


GO