CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__history_store] (
    [timemark]     DATETIME2 (6)  NULL,
    [table_name]   VARCHAR (8000) NULL,
    [pk_date_src]  VARCHAR (8000) NULL,
    [pk_date_dest] VARCHAR (8000) NULL,
    [record_state] INT            NULL
);


GO