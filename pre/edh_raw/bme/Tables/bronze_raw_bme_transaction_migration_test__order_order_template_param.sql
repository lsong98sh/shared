CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__order_order_template_param] (
    [ID]                BIGINT         NULL,
    [ORDER_TEMPLATE_ID] BIGINT         NULL,
    [PARAM_NAME]        VARCHAR (8000) NULL,
    [PARAM_VALUE]       VARCHAR (8000) NULL,
    [CREATED_TIME]      DATETIME2 (6)  NULL,
    [UPDATED_TIME]      DATETIME2 (6)  NULL
);


GO