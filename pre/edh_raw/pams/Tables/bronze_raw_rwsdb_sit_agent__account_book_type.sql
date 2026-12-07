CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__account_book_type] (
    [ACCOUNT_BOOK_TYPE_ID]     BIGINT         NULL,
    [ACCOUNT_BOOK_NAME]        VARCHAR (8000) NULL,
    [ACCOUNT_BOOK_KEY]         VARCHAR (8000) NULL,
    [ACCOUNT_BOOK_DESCRIPTION] VARCHAR (8000) NULL,
    [STATUS]                   VARCHAR (8000) NULL,
    [STATUS_TIME]              DATETIME2 (6)  NULL,
    [CREATE_TIME]              DATETIME2 (6)  NULL,
    [UPDATE_TIME]              DATETIME2 (6)  NULL,
    [CREATOR]                  VARCHAR (8000) NULL,
    [UPDATER]                  VARCHAR (8000) NULL
);


GO