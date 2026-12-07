CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_hotel_package_code_tax] (
    [ID]               INT            NULL,
    [HOTEL_CODE]       VARCHAR (8000) NULL,
    [PACKAGE_CODE]     VARCHAR (8000) NULL,
    [TRANSACTION_CODE] VARCHAR (8000) NULL,
    [GST]              DECIMAL (10)   NULL,
    [SERVICE_CHARGE]   DECIMAL (10)   NULL,
    [CREATED_AT]       DATETIME2 (6)  NULL,
    [UPDATED_AT]       DATETIME2 (6)  NULL
);


GO