CREATE TABLE [bme].[bronze_raw_bmepaymentsit__payment_sub_order] (
    [ID]                    BIGINT          NULL,
    [PAYMENT_ORDER_ID]      BIGINT          NULL,
    [EXTERNAL_SUB_ORDER_NO] VARCHAR (8000)  NULL,
    [MONTH]                 INT             NULL,
    [PAYMENT_TYPE]          VARCHAR (8000)  NULL,
    [PAYMENT_SUB_TYPE]      VARCHAR (8000)  NULL,
    [PAYMENT_GATEWAY_ID]    VARCHAR (8000)  NULL,
    [PAYMENT_AMOUNT]        DECIMAL (18, 2) NULL,
    [PAYMENT_CURRENCY]      VARCHAR (8000)  NULL,
    [PAYMENT_TIME]          DATETIME2 (6)   NULL,
    [PAYMENT_STATUS]        INT             NULL,
    [CHANNEL_TXN_ID]        VARCHAR (8000)  NULL,
    [CHANNEL_TXN_TIME]      DATETIME2 (6)   NULL,
    [ERROR_CODE]            VARCHAR (8000)  NULL,
    [ERROR_MSG]             VARCHAR (8000)  NULL,
    [CREATE_TIME]           DATETIME2 (6)   NULL,
    [UPDATE_TIME]           DATETIME2 (6)   NULL,
    [PAYMENT_CHANNEL]       VARCHAR (8000)  NULL,
    [ORDER_TYPE]            VARCHAR (8000)  NULL,
    [ORDER_NAME]            VARCHAR (8000)  NULL
);


GO