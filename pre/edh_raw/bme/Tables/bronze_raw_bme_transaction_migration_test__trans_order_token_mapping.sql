CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_order_token_mapping] (
    [id]                     BIGINT         NULL,
    [order_no]               VARCHAR (8000) NULL,
    [token]                  VARCHAR (8000) NULL,
    [token_status]           VARCHAR (8000) NULL,
    [email]                  VARCHAR (8000) NULL,
    [token_expire_date_time] DATETIME2 (6)  NULL,
    [create_date_time]       DATETIME2 (6)  NULL,
    [update_date_time]       DATETIME2 (6)  NULL
);


GO