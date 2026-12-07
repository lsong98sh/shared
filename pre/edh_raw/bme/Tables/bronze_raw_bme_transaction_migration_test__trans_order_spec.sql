CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_order_spec] (
    [id]           BIGINT         NULL,
    [order_no]     VARCHAR (8000) NULL,
    [sub_order_no] VARCHAR (8000) NULL,
    [spec_name]    VARCHAR (8000) NULL,
    [spec_value]   VARCHAR (8000) NULL,
    [trans_month]  INT            NULL,
    [create_time]  DATETIME2 (6)  NULL,
    [update_time]  DATETIME2 (6)  NULL
);


GO