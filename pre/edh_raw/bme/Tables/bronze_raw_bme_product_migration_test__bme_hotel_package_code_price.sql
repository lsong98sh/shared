CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_hotel_package_code_price] (
    [id]           VARCHAR (8000)  NULL,
    [PACKAGE_CODE] VARCHAR (8000)  NULL,
    [HOTEL_CODE]   VARCHAR (8000)  NULL,
    [PRICE]        DECIMAL (12, 2) NULL,
    [START_DATE]   DATETIME2 (6)   NULL,
    [END_DATE]     DATETIME2 (6)   NULL,
    [CREATED_AT]   DATETIME2 (6)   NULL,
    [UPDATED_AT]   DATETIME2 (6)   NULL
);


GO