CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__account_profile] (
    [ACCOUNT_ID]  BIGINT         NULL,
    [TA_ID]       BIGINT         NULL,
    [STATUS]      VARCHAR (8000) NULL,
    [STATUS_TIME] DATETIME2 (6)  NULL,
    [CREATE_TIME] DATETIME2 (6)  NULL,
    [UPDATE_TIME] DATETIME2 (6)  NULL,
    [CREATOR]     VARCHAR (8000) NULL,
    [UPDATER]     VARCHAR (8000) NULL
);


GO