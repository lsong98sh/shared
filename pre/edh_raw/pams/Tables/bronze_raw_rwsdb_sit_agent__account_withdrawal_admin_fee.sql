CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__account_withdrawal_admin_fee] (
    [ID]                   INT             NULL,
    [ACCOUNT_BOOK_FLOW_ID] BIGINT          NULL,
    [ACCOUNT_BOOK_ID]      BIGINT          NULL,
    [INVOICE_NO]           VARCHAR (8000)  NULL,
    [PERCENT_VALUE]        DECIMAL (4, 2)  NULL,
    [PAY_METHOD]           VARCHAR (8000)  NULL,
    [AMOUNT]               DECIMAL (23, 2) NULL,
    [BEF_GST_AMOUNT]       DECIMAL (23, 2) NULL,
    [GST_AMOUNT]           DECIMAL (23, 2) NULL,
    [ACCOUNTING_DATE]      DATETIME2 (6)   NULL,
    [CREATE_TIME]          DATETIME2 (6)   NULL,
    [UPDATE_TIME]          DATETIME2 (6)   NULL
);


GO