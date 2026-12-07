CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__account_speed_type] (
    [ID]             BIGINT         NULL,
    [CREDIT_CARD]    VARCHAR (8000) NULL,
    [SPEED_TYPE_KEY] VARCHAR (8000) NULL,
    [STATUS]         VARCHAR (8000) NULL,
    [STATUS_TIME]    DATETIME2 (6)  NULL,
    [CREATE_TIME]    DATETIME2 (6)  NULL,
    [UPDATE_TIME]    DATETIME2 (6)  NULL,
    [CREATOR]        VARCHAR (8000) NULL,
    [UPDATER]        VARCHAR (8000) NULL
);


GO