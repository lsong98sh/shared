CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__order_order_property] (
    [ID]                   BIGINT         NULL,
    [ORDER_ID]             VARCHAR (8000) NULL,
    [PROPERTY_NAME]        VARCHAR (8000) NULL,
    [PROPERTY_VALUE]       VARCHAR (8000) NULL,
    [PROPERTY_VALUE_INDEX] VARCHAR (8000) NULL,
    [REVISION]             INT            NULL,
    [CREATED_TIME]         DATETIME2 (6)  NULL,
    [UPDATED_TIME]         DATETIME2 (6)  NULL
);


GO