CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_sub_order] (
    [sub_order_no]      VARCHAR (8000) NULL,
    [order_no]          VARCHAR (8000) NULL,
    [sub_order_channel] VARCHAR (8000) NULL,
    [sub_order_status]  VARCHAR (8000) NULL,
    [trans_month]       INT            NULL,
    [create_time]       DATETIME2 (6)  NULL,
    [sub_order_type]    VARCHAR (8000) NULL,
    [fee_type]          VARCHAR (8000) NULL
);


GO