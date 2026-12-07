CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_session] (
    [ID]                        BIGINT         NULL,
    [MONTH]                     INT            NULL,
    [SESSION_KEY]               VARCHAR (8000) NULL,
    [USER_CODE]                 VARCHAR (8000) NULL,
    [ACCESS_TOKEN]              VARCHAR (8000) NULL,
    [REFRESH_TOKEN]             VARCHAR (8000) NULL,
    [ACCESS_TOKEN_EXPIRE_TIME]  DATETIME2 (6)  NULL,
    [REFRESH_TOKEN_EXPIRE_TIME] DATETIME2 (6)  NULL,
    [LOGIN_TIME]                DATETIME2 (6)  NULL,
    [LOGOUT_TIME]               DATETIME2 (6)  NULL,
    [CREATE_DATE]               DATETIME2 (6)  NULL,
    [UPDATE_DATE]               DATETIME2 (6)  NULL
);


GO