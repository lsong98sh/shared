CREATE TABLE [bme].[bronze_raw_bmereport__report_sync_dictionary] (
    [ID]                 BIGINT         NULL,
    [DICT_TYPE]          VARCHAR (8000) NULL,
    [DICT_TYPE_NAME]     VARCHAR (8000) NULL,
    [DICT_SUB_TYPE]      VARCHAR (8000) NULL,
    [DICT_SUB_TYPE_NAME] VARCHAR (8000) NULL,
    [DICT_ID]            VARCHAR (8000) NULL,
    [DICT_NAME]          VARCHAR (8000) NULL,
    [STATUS]             VARCHAR (8000) NULL,
    [ORIGIN_SYSTEM]      VARCHAR (8000) NULL,
    [CREATE_TIME]        DATETIME2 (6)  NULL,
    [UPDATE_TIME]        DATETIME2 (6)  NULL
);


GO