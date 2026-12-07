CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__order_order_template_filter] (
    [id]                BIGINT         NULL,
    [ORDER_TEMPLATE_ID] BIGINT         NULL,
    [FILTER_DEFINE]     VARCHAR (8000) NULL,
    [PARAMS]            VARCHAR (8000) NULL,
    [CREATED_TIME]      DATETIME2 (6)  NULL,
    [UPDATED_TIME]      DATETIME2 (6)  NULL
);


GO