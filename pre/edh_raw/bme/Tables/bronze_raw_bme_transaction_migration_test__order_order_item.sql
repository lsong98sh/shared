CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__order_order_item] (
    [ID]           BIGINT         NULL,
    [ORDER_ID]     VARCHAR (8000) NULL,
    [OFFER_ID]     VARCHAR (8000) NULL,
    [OFFER_TYPE]   VARCHAR (8000) NULL,
    [OFFER_COUNT]  INT            NULL,
    [REVISION]     INT            NULL,
    [CREATED_TIME] DATETIME2 (6)  NULL,
    [UPDATED_TIME] DATETIME2 (6)  NULL
);


GO