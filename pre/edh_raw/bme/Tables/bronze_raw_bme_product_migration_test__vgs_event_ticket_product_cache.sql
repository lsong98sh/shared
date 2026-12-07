CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__vgs_event_ticket_product_cache] (
    [ID]                      BIGINT          NULL,
    [PRODUCT_CODE]            VARCHAR (8000)  NULL,
    [PRODUCT_NAME]            VARCHAR (8000)  NULL,
    [PRODUCT_ID]              VARCHAR (8000)  NULL,
    [PRODUCT_NO]              VARCHAR (8000)  NULL,
    [EVENT_CODE]              VARCHAR (8000)  NULL,
    [ACCOUNT_CODE]            VARCHAR (8000)  NULL,
    [PRICE_INVENTORY_DATE]    DATETIME2 (6)   NULL,
    [PRICE_INVENTORY_TIMING]  VARCHAR (8000)  NULL,
    [PRICE]                   DECIMAL (10, 2) NULL,
    [PRICE_TYPE]              VARCHAR (8000)  NULL,
    [INVENTORY_QUANTITY]      INT             NULL,
    [SEAT_CATEGORY_CODE]      VARCHAR (8000)  NULL,
    [EXTERNAL_PERFORMANCE_ID] VARCHAR (8000)  NULL,
    [CREATED_TIME]            DATETIME2 (6)   NULL,
    [MODIFY_TIME]             DATETIME2 (6)   NULL,
    [PERFORMANCEQTY]          INT             NULL,
    [LANGUAGE]                VARCHAR (8000)  NULL
);


GO