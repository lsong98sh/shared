CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_speed_type_consolidate] (
    [ID]                  BIGINT         NULL,
    [BUSINESS_TYPE]       VARCHAR (8000) NULL,
    [SPEED_TYPE_KEY]      VARCHAR (8000) NULL,
    [SPEED_TYPE_KEY_DESC] VARCHAR (8000) NULL,
    [BUSINESS_UNITS]      VARCHAR (8000) NULL,
    [TAG_TO]              VARCHAR (8000) NULL,
    [CREATE_TIME]         DATETIME2 (6)  NULL,
    [UPDATE_TIME]         DATETIME2 (6)  NULL,
    [UPDATER]             VARCHAR (8000) NULL,
    [UPDATER_ID]          VARCHAR (8000) NULL,
    [CREATOR]             VARCHAR (8000) NULL,
    [CREATOR_ID]          VARCHAR (8000) NULL
);


GO