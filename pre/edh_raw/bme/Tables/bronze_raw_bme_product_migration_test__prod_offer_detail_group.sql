CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_offer_detail_group] (
    [ID]           BIGINT         NULL,
    [OFFER_NO]     VARCHAR (8000) NULL,
    [GROUP_NAME]   VARCHAR (8000) NULL,
    [GROUP_TYPE]   VARCHAR (8000) NULL,
    [MIN_QUANTITY] BIGINT         NULL,
    [MAX_QUANTITY] BIGINT         NULL,
    [CREATE_TIME]  DATETIME2 (6)  NULL,
    [UPDATE_TIME]  DATETIME2 (6)  NULL
);


GO