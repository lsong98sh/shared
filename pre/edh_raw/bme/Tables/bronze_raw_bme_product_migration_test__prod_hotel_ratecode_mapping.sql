CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_hotel_ratecode_mapping] (
    [ID]                  INT            NULL,
    [GROUP_ID]            VARCHAR (8000) NULL,
    [RATE_CODE_ID]        INT            NULL,
    [RELATION_TYPE]       VARCHAR (8000) NULL,
    [RELATION_KEY]        VARCHAR (8000) NULL,
    [EFFECTIVE_DATE_FROM] DATETIME2 (6)  NULL,
    [EFFECTIVE_DATE_TO]   DATETIME2 (6)  NULL,
    [CREATE_TIME]         DATETIME2 (6)  NULL
);


GO