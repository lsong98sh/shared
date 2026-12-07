CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__order_operation_log_info] (
    [ID]                   BIGINT         NULL,
    [OPERATOR_ID]          VARCHAR (8000) NULL,
    [CXMID]                VARCHAR (8000) NULL,
    [OPERATION_CONTENT_ID] VARCHAR (8000) NULL,
    [OPERATION_TYPE]       VARCHAR (8000) NULL,
    [CHANNEL]              VARCHAR (8000) NULL,
    [BUSINESS_TYPE]        VARCHAR (8000) NULL,
    [OPERATION_TIME]       DATETIME2 (6)  NULL,
    [SUB_TYPE]             VARCHAR (8000) NULL,
    [PAYLOAD]              VARCHAR (8000) NULL
);


GO