CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_uaa_feature] (
    [ID]                     BIGINT         NULL,
    [FEATURE_CODE]           VARCHAR (8000) NULL,
    [FEATURE_NAME]           VARCHAR (8000) NULL,
    [API_PATH]               VARCHAR (8000) NULL,
    [OPERATION_NAME]         VARCHAR (8000) NULL,
    [COMMENTS]               VARCHAR (8000) NULL,
    [STATE]                  VARCHAR (8000) NULL,
    [CREATE_DATE]            DATETIME2 (6)  NULL,
    [UPDATE_DATE]            DATETIME2 (6)  NULL,
    [APP_CODE]               VARCHAR (8000) NULL,
    [REQUEST_FIELD_CONTROL]  VARCHAR (8000) NULL,
    [RESPONSE_FIELD_CONTROL] VARCHAR (8000) NULL,
    [VALIDATION_2FA]         VARCHAR (8000) NULL
);


GO