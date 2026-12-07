CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__order_order] (
    [ID]                  BIGINT          NULL,
    [ORDER_ID]            VARCHAR (8000)  NULL,
    [USER_ID]             VARCHAR (8000)  NULL,
    [CUSTOMER_ID]         VARCHAR (8000)  NULL,
    [CHANNEL]             VARCHAR (8000)  NULL,
    [ORDER_TEMPLATE_TYPE] VARCHAR (8000)  NULL,
    [ORDER_PRICE]         DECIMAL (32, 2) NULL,
    [STATUS]              VARCHAR (8000)  NULL,
    [COMMENT]             VARCHAR (8000)  NULL,
    [REVISION]            INT             NULL,
    [CREATE_TIME]         DATETIME2 (6)   NULL,
    [PAY_TIME]            DATETIME2 (6)   NULL,
    [CANCEL_TIME]         DATETIME2 (6)   NULL,
    [COMPLETE_TIME]       DATETIME2 (6)   NULL,
    [UPDATED_TIME]        DATETIME2 (6)   NULL
);


GO