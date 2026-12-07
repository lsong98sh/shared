CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_offer_code] (
    [ID]              BIGINT         NULL,
    [PROMOTION_CODE]  VARCHAR (8000) NULL,
    [PROMOTION_NAME]  VARCHAR (8000) NULL,
    [PROMOTION_DESC]  VARCHAR (8000) NULL,
    [EXCLUDE_PRODUCT] SMALLINT       NULL,
    [STATUS]          VARCHAR (8000) NULL,
    [CREATE_TIME]     DATETIME2 (6)  NULL,
    [UPDATE_TIME]     DATETIME2 (6)  NULL
);


GO