CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__undo_log] (
    [id]            BIGINT           NULL,
    [branch_id]     BIGINT           NULL,
    [xid]           VARCHAR (8000)   NULL,
    [context]       VARCHAR (8000)   NULL,
    [rollback_info] VARBINARY (8000) NULL,
    [log_status]    INT              NULL,
    [log_created]   DATETIME2 (6)    NULL,
    [log_modified]  DATETIME2 (6)    NULL,
    [ext]           VARCHAR (8000)   NULL
);


GO