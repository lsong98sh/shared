CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__order_order_template] (
    [ID]              BIGINT         NULL,
    [ORDER_OPERATOR]  VARCHAR (8000) NULL,
    [TEMPLATE_DEFINE] VARCHAR (8000) NULL,
    [TEMPLATE_TYPE]   VARCHAR (8000) NULL,
    [TEMPLATE_ODER]   INT            NULL,
    [REVISION]        INT            NULL,
    [CREATED_TIME]    DATETIME2 (6)  NULL,
    [UPDATED_TIME]    DATETIME2 (6)  NULL
);


GO