CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_feature] (
    [ID]                     BIGINT         NULL,
    [FEATURE_CODE]           VARCHAR (8000) NULL,
    [FEATURE_NAME]           VARCHAR (8000) NULL,
    [PATH]                   VARCHAR (8000) NULL,
    [METHOD]                 VARCHAR (8000) NULL,
    [NEED_AUTH]              VARCHAR (8000) NULL,
    [REQUEST_FIELD_CONTROL]  VARCHAR (8000) NULL,
    [RESPONSE_FIELD_CONTROL] VARCHAR (8000) NULL,
    [APP_CODE]               VARCHAR (8000) NULL,
    [STATUS]                 VARCHAR (8000) NULL,
    [REMARKS]                VARCHAR (8000) NULL,
    [CREATE_DATE]            DATETIME2 (6)  NULL,
    [UPDATE_DATE]            DATETIME2 (6)  NULL
);


GO