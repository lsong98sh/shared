CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_profile_inventory] (
    [ID]             BIGINT         NULL,
    [RESOURCE_TYPE]  VARCHAR (8000) NULL,
    [RESOURCE_NO]    VARCHAR (8000) NULL,
    [INVENTORY_TYPE] VARCHAR (8000) NULL,
    [START_RANGE]    DATETIME2 (6)  NULL,
    [END_RANGE]      DATETIME2 (6)  NULL,
    [CREATE_TIME]    DATETIME2 (6)  NULL,
    [CREATE_BY]      VARCHAR (8000) NULL,
    [UPDATE_TIME]    DATETIME2 (6)  NULL
);


GO