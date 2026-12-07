CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_hotel_price] (
    [ID]               BIGINT          NULL,
    [HOTEL_ID]         VARCHAR (8000)  NULL,
    [ROOM_TYPE]        VARCHAR (8000)  NULL,
    [INVENTORY_DATE]   DATETIME2 (6)   NULL,
    [RATE_CODE]        VARCHAR (8000)  NULL,
    [PRICE]            DECIMAL (16, 2) NULL,
    [RESTRICTION_TYPE] VARCHAR (8000)  NULL,
    [NUM_OF_DAY]       INT             NULL,
    [CREATED_TIME]     DATETIME2 (6)   NULL,
    [MODIFY_TIME]      DATETIME2 (6)   NULL
);


GO