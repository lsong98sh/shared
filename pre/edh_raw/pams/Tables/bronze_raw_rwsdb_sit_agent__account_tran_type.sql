CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__account_tran_type] (
    [ID]                BIGINT         NULL,
    [ACCOUNT_BOOK_TYPE] VARCHAR (8000) NULL,
    [TRAN_NAME]         VARCHAR (8000) NULL,
    [TRAN_KEY]          VARCHAR (8000) NULL,
    [TRAN_DESCRIPTION]  VARCHAR (8000) NULL,
    [FLOW]              INT            NULL,
    [STATUS]            VARCHAR (8000) NULL,
    [STATUS_TIME]       DATETIME2 (6)  NULL,
    [CREATE_TIME]       DATETIME2 (6)  NULL,
    [UPDATE_TIME]       DATETIME2 (6)  NULL,
    [CREATOR]           VARCHAR (8000) NULL,
    [UPDATER]           VARCHAR (8000) NULL
);


GO