CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_order_rehandle] (
    [ID]             INT            NULL,
    [ORDER_NO]       VARCHAR (8000) NULL,
    [REHANDLE_TYPE]  INT            NULL,
    [TPL_NAME]       VARCHAR (8000) NULL,
    [STOP_NODE_STEP] INT            NULL,
    [EXEC_RESULT]    VARCHAR (8000) NULL,
    [EXEC_MESSAGE]   VARCHAR (8000) NULL,
    [RETRY_TIME]     INT            NULL,
    [CREATE_TIME]    DATETIME2 (6)  NULL,
    [UPDATE_TIME]    DATETIME2 (6)  NULL
);


GO