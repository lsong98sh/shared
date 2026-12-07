CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__ticket_product_price_cache] (
    [id]          BIGINT          NULL,
    [product_no]  VARCHAR (8000)  NULL,
    [price_type]  VARCHAR (8000)  NULL,
    [date]        DATETIME2 (6)   NULL,
    [timing]      VARCHAR (8000)  NULL,
    [price]       DECIMAL (10, 2) NULL,
    [create_time] DATETIME2 (6)   NULL,
    [update_time] DATETIME2 (6)   NULL
);


GO