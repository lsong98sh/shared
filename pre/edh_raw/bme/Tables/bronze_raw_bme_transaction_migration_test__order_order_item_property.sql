CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__order_order_item_property] (
    [ID]               BIGINT         NULL,
    [ORDER_ID]         VARCHAR (8000) NULL,
    [ORDER_ITEM_ID]    VARCHAR (8000) NULL,
    [OFFER_ID]         VARCHAR (8000) NULL,
    [PROP_NAME]        VARCHAR (8000) NULL,
    [PROP_VALUE]       VARCHAR (8000) NULL,
    [PROP_VALUE_INDEX] VARCHAR (8000) NULL,
    [REVISION]         INT            NULL,
    [CREATED_BY]       VARCHAR (8000) NULL,
    [UPDATED_TIME]     DATETIME2 (6)  NULL
);


GO