CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__account_attr] (
    [ACCOUNT_ATTR_ID] BIGINT         NULL,
    [ACCOUNT_ID]      BIGINT         NULL,
    [ATTR_NAME]       VARCHAR (8000) NULL,
    [ATTR_VALUE]      VARCHAR (8000) NULL,
    [STATUS]          VARCHAR (8000) NULL,
    [STATUS_TIME]     DATETIME2 (6)  NULL,
    [CREATE_TIME]     DATETIME2 (6)  NULL,
    [UPDATE_TIME]     DATETIME2 (6)  NULL,
    [CREATOR]         VARCHAR (8000) NULL,
    [UPDATER]         VARCHAR (8000) NULL
);


GO