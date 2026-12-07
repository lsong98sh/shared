CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[user_feature] (
    [framework_source_name]  VARCHAR (8000) NULL,
    [framework_created_eid]  BIGINT         NULL,
    [framework_updated_eid]  BIGINT         NULL,
    [framework_updated_at]   DATETIME2 (6)  NULL,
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