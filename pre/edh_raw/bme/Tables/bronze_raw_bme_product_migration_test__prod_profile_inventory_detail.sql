CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_profile_inventory_detail] (
    [ID]               INT            NULL,
    [RESOURCE_TYPE]    VARCHAR (8000) NULL,
    [RESOURCE_NO]      VARCHAR (8000) NULL,
    [TRANS_MONTH]      VARCHAR (8000) NULL,
    [INVENTORY_TYPE]   VARCHAR (8000) NULL,
    [INVENTORY_DATE]   DATETIME2 (6)  NULL,
    [TOTAL_AMOUNT]     BIGINT         NULL,
    [HOLD_AMOUNT]      BIGINT         NULL,
    [SOLD_AMOUNT]      BIGINT         NULL,
    [AVAILABLE_AMOUNT] BIGINT         NULL,
    [THRESHOLD]        BIGINT         NULL,
    [ALERT]            VARCHAR (8000) NULL,
    [CREATE_TIME]      DATETIME2 (6)  NULL,
    [CREATE_BY]        VARCHAR (8000) NULL,
    [UPDATE_TIME]      DATETIME2 (6)  NULL
);


GO