CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__account_book_20221122_bkp] (
    [ACCOUNT_BOOK_ID]        BIGINT          NULL,
    [ACCOUNT_ID]             BIGINT          NULL,
    [ACCOUNT_BOOK_TYPE]      VARCHAR (8000)  NULL,
    [EXPIRE_DATE]            DATETIME2 (6)   NULL,
    [SOURCE_ACCOUNT_BOOK_ID] VARCHAR (8000)  NULL,
    [SOURCE_SYSTEM]          VARCHAR (8000)  NULL,
    [BALANCE]                DECIMAL (23, 2) NULL,
    [STATUS]                 VARCHAR (8000)  NULL,
    [STATUS_TIME]            DATETIME2 (6)   NULL,
    [CREATE_TIME]            DATETIME2 (6)   NULL,
    [UPDATE_TIME]            DATETIME2 (6)   NULL,
    [CREATOR]                VARCHAR (8000)  NULL,
    [UPDATER]                VARCHAR (8000)  NULL,
    [REMARK]                 VARCHAR (8000)  NULL
);


GO