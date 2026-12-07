CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__sub_system_order_status_for_void] (
    [id]              BIGINT         NULL,
    [order_no]        VARCHAR (8000) NULL,
    [sub_system]      VARCHAR (8000) NULL,
    [confirmation_no] VARCHAR (8000) NULL,
    [latest_status]   VARCHAR (8000) NULL,
    [update_time]     DATETIME2 (6)  NULL
);


GO