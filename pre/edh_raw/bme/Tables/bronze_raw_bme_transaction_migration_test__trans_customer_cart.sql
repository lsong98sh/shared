CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_customer_cart] (
    [cart_id]       BIGINT         NULL,
    [customer_type] VARCHAR (8000) NULL,
    [customer_id]   VARCHAR (8000) NULL,
    [create_time]   DATETIME2 (6)  NULL,
    [expiry_time]   DATETIME2 (6)  NULL
);


GO