CREATE TABLE [bme].[bronze_raw_bmepaymentsit__payment_order] (
    [ID]                BIGINT         NULL,
    [EXTERNAL_ORDER_NO] VARCHAR (8000) NULL,
    [SOURCE]            VARCHAR (8000) NULL,
    [MONTH]             INT            NULL,
    [MEMBER_NO]         VARCHAR (8000) NULL,
    [MEMBER_TYPE]       VARCHAR (8000) NULL,
    [PAYMENT_STATUS]    INT            NULL,
    [PAYMENT_DESC]      VARCHAR (8000) NULL,
    [CREATE_TIME]       DATETIME2 (6)  NULL,
    [UPDATE_TIME]       DATETIME2 (6)  NULL,
    [TRANSACTION_TYPE]  VARCHAR (8000) NULL,
    [ALIAS_ORDER_ID]    VARCHAR (8000) NULL,
    [brand]             VARCHAR (8000) NULL
);


GO