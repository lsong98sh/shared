CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__order_operate_status] (
    [ID]                BIGINT         NULL,
    [ORDER_ID]          VARCHAR (8000) NULL,
    [ORDER_SOURCE_TYPE] VARCHAR (8000) NULL,
    [OPERATE_TYPE]      VARCHAR (8000) NULL,
    [PENDING_STATUS]    VARCHAR (8000) NULL,
    [FAILED_CODE]       VARCHAR (8000) NULL,
    [FAILED_MSG]        VARCHAR (8000) NULL,
    [CREATED_TIME]      DATETIME2 (6)  NULL,
    [MODIFY_TIME]       DATETIME2 (6)  NULL
);


GO