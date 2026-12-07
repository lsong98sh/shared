CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_hotel_rate_code_price_and_inventory] (
    [id]               BIGINT          NULL,
    [hotel_code]       VARCHAR (8000)  NULL,
    [room_type]        VARCHAR (8000)  NULL,
    [rate_code]        VARCHAR (8000)  NULL,
    [inventory]        BIGINT          NULL,
    [price]            DECIMAL (12, 2) NULL,
    [currency]         VARCHAR (8000)  NULL,
    [current_date]     DATETIME2 (6)   NULL,
    [created_at]       DATETIME2 (6)   NULL,
    [updated_at]       DATETIME2 (6)   NULL,
    [base_rate]        DECIMAL (12, 2) NULL,
    [tax_and_fees]     DECIMAL (12, 2) NULL,
    [restriction_type] VARCHAR (8000)  NULL
);


GO