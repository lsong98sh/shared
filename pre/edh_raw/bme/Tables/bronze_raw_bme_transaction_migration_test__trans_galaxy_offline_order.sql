CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_galaxy_offline_order] (
    [id]                   BIGINT         NULL,
    [order_no]             VARCHAR (8000) NULL,
    [trans_month]          INT            NULL,
    [order_time]           DATETIME2 (6)  NULL,
    [order_status]         VARCHAR (8000) NULL,
    [trans_type]           VARCHAR (8000) NULL,
    [order_amount]         VARCHAR (8000) NULL,
    [payment_model]        VARCHAR (8000) NULL,
    [payment_status]       VARCHAR (8000) NULL,
    [payment_amount]       VARCHAR (8000) NULL,
    [payment_time]         DATETIME2 (6)  NULL,
    [payment_reference_no] VARCHAR (8000) NULL,
    [create_time]          DATETIME2 (6)  NULL,
    [update_time]          DATETIME2 (6)  NULL
);


GO