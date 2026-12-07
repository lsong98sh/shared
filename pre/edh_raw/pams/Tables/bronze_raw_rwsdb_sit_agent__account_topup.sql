CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__account_topup] (
    [ID]                   BIGINT          NULL,
    [ACCOUNT_BOOK_ID]      BIGINT          NULL,
    [ACCOUNT_ID]           BIGINT          NULL,
    [ACCOUNT_BOOK_TYPE]    VARCHAR (8000)  NULL,
    [PAYMENT_ORDER_ID]     VARCHAR (8000)  NULL,
    [PAYMENT_PAGE_URL]     VARCHAR (8000)  NULL,
    [PAYMENT_AMOUNT]       DECIMAL (23, 2) NULL,
    [PAYMENT_CURRENCY]     VARCHAR (8000)  NULL,
    [PAYMENT_ORDER_STATUS] VARCHAR (8000)  NULL,
    [PAYMENT_TIME]         DATETIME2 (6)   NULL,
    [VERSION]              INT             NULL,
    [REMARK]               VARCHAR (8000)  NULL,
    [STATUS]               VARCHAR (8000)  NULL,
    [STATUS_TIME]          DATETIME2 (6)   NULL,
    [CREATE_TIME]          DATETIME2 (6)   NULL,
    [UPDATE_TIME]          DATETIME2 (6)   NULL,
    [CREATOR]              VARCHAR (8000)  NULL,
    [UPDATER]              VARCHAR (8000)  NULL,
    [PAYMENT_CARD_TYPE]    VARCHAR (8000)  NULL
);


GO