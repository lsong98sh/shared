CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_profile] (
    [ID]             BIGINT         NULL,
    [USER_CODE]      VARCHAR (8000) NULL,
    [USER_TYPE]      VARCHAR (8000) NULL,
    [PWD]            VARCHAR (8000) NULL,
    [EFFECTIVE_DATE] DATETIME2 (6)  NULL,
    [EXPIRY_DATE]    DATETIME2 (6)  NULL,
    [LOGIN_FAIL]     DECIMAL (6)    NULL,
    [CREATE_BY]      VARCHAR (8000) NULL,
    [STATUS]         VARCHAR (8000) NULL,
    [CREATE_DATE]    DATETIME2 (6)  NULL,
    [UPDATE_DATE]    DATETIME2 (6)  NULL
);


GO