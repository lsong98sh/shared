CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_uaa_role] (
    [ROLE_NAME]                  VARCHAR (8000) NULL,
    [COMMENTS]                   VARCHAR (8000) NULL,
    [ROLE_CODE]                  VARCHAR (8000) NULL,
    [IS_LOCKED]                  VARCHAR (8000) NULL,
    [ACCESS_TOKEN_VALID_SECOND]  BIGINT         NULL,
    [REFRESH_TOKEN_VALID_SECOND] BIGINT         NULL,
    [STATE]                      VARCHAR (8000) NULL,
    [REPORT_ROLE]                VARCHAR (8000) NULL,
    [CREATED_DATE]               DATETIME2 (6)  NULL,
    [UPDATE_DATE]                DATETIME2 (6)  NULL
);


GO