CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__account_bill] (
    [ACCOUNT_BILL_ID]   BIGINT          NULL,
    [ACCOUNT_BOOK_ID]   BIGINT          NULL,
    [ACCOUNT_ID]        BIGINT          NULL,
    [IN_COMING_BALANCE] DECIMAL (23, 2) NULL,
    [OUT_GOING_BALANCE] DECIMAL (23, 2) NULL,
    [CUR_BALANCE]       DECIMAL (23, 2) NULL,
    [BILL_DATE]         DATETIME2 (6)   NULL,
    [START_DATE]        DATETIME2 (6)   NULL,
    [END_DATE]          DATETIME2 (6)   NULL,
    [TYPE]              VARCHAR (8000)  NULL,
    [REMARK]            VARCHAR (8000)  NULL,
    [STATUS]            VARCHAR (8000)  NULL,
    [STATUS_TIME]       DATETIME2 (6)   NULL,
    [CREATE_TIME]       DATETIME2 (6)   NULL,
    [UPDATE_TIME]       DATETIME2 (6)   NULL,
    [CREATOR]           VARCHAR (8000)  NULL,
    [UPDATER]           VARCHAR (8000)  NULL
);


GO