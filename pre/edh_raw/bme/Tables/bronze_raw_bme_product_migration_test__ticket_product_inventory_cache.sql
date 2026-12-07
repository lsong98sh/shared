CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__ticket_product_inventory_cache] (
    [ID]                      BIGINT         NULL,
    [PRODUCT_NO]              VARCHAR (8000) NULL,
    [INVENTORY_DATE]          DATETIME2 (6)  NULL,
    [INVENTORY_TIMING]        VARCHAR (8000) NULL,
    [INVENTORY_QUANTITY]      INT            NULL,
    [SEAT_CATEGORY_CODE]      VARCHAR (8000) NULL,
    [EXTERNAL_PERFORMANCE_ID] VARCHAR (8000) NULL,
    [CREATED_TIME]            DATETIME2 (6)  NULL,
    [UPDATED_TIME]            DATETIME2 (6)  NULL
);


GO