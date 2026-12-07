CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__vgs_normal_ticket_product_cache] (
    [ID]              BIGINT          NULL,
    [PRODUCT_CODE]    VARCHAR (8000)  NULL,
    [PRODUCT_NAME]    VARCHAR (8000)  NULL,
    [PRODUCT_ID]      VARCHAR (8000)  NULL,
    [PRODUCT_NO]      VARCHAR (8000)  NULL,
    [SALE_CHANNEL_ID] VARCHAR (8000)  NULL,
    [PRICE]           DECIMAL (10, 2) NULL,
    [PRICE_TYPE]      VARCHAR (8000)  NULL,
    [CREATED_TIME]    DATETIME2 (6)   NULL,
    [MODIFY_TIME]     DATETIME2 (6)   NULL
);


GO