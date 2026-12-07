CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__account_dictionary] (
    [ID]              BIGINT         NULL,
    [DICT_GROUP]      VARCHAR (8000) NULL,
    [DICT_KEY]        VARCHAR (8000) NULL,
    [DICT_VALUE]      VARCHAR (8000) NULL,
    [DICT_VALUE_TYPE] VARCHAR (8000) NULL,
    [REMARK]          VARCHAR (8000) NULL,
    [STATUS]          VARCHAR (8000) NULL,
    [STATUS_TIME]     DATETIME2 (6)  NULL,
    [CREATE_TIME]     DATETIME2 (6)  NULL,
    [UPDATE_TIME]     DATETIME2 (6)  NULL,
    [CREATOR]         VARCHAR (8000) NULL,
    [UPDATER]         VARCHAR (8000) NULL
);


GO