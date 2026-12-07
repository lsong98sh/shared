CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_dynamic_price] (
    [ID]           BIGINT          NULL,
    [PROD_NO]      VARCHAR (8000)  NULL,
    [PROD_TYPE]    VARCHAR (8000)  NULL,
    [MATCH_AMOUNT] BIGINT          NULL,
    [PRICE]        DECIMAL (12, 2) NULL,
    [THRESHOLD]    VARCHAR (8000)  NULL,
    [ALERT]        BIGINT          NULL,
    [CREATE_TIME]  DATETIME2 (6)   NULL,
    [UPDATE_TIME]  DATETIME2 (6)   NULL
);


GO