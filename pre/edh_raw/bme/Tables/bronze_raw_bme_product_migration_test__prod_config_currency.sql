CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_config_currency] (
    [ID]            BIGINT          NULL,
    [CURRENCY_CODE] VARCHAR (8000)  NULL,
    [CURRENCY_NAME] VARCHAR (8000)  NULL,
    [CURRENCY_RATE] DECIMAL (16, 4) NULL,
    [COUNTRY]       VARCHAR (8000)  NULL,
    [DESCRIPTION]   VARCHAR (8000)  NULL,
    [CREATE_TIME]   DATETIME2 (6)   NULL,
    [UPDATE_TIME]   DATETIME2 (6)   NULL
);


GO