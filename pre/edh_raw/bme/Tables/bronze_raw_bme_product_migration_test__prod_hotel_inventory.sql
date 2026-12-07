CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_hotel_inventory] (
    [ID]               BIGINT         NULL,
    [HOTEL_ID]         VARCHAR (8000) NULL,
    [ROOM_TYPE]        VARCHAR (8000) NULL,
    [INVENTORY_DATE]   DATETIME2 (6)  NULL,
    [TOTAL_AMOUNT]     INT            NULL,
    [AVAILABLE_AMOUNT] INT            NULL,
    [CREATED_TIME]     DATETIME2 (6)  NULL,
    [MODIFY_TIME]      DATETIME2 (6)  NULL
);


GO