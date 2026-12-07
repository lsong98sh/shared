CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_role] (
    [ID]                         BIGINT         NULL,
    [ROLE_CODE]                  VARCHAR (8000) NULL,
    [ROLE_NAME]                  VARCHAR (8000) NULL,
    [ROLE_TYPE]                  VARCHAR (8000) NULL,
    [ACCESS_TOKEN_VALID_SECOND]  BIGINT         NULL,
    [REFRESH_TOKEN_VALID_SECOND] BIGINT         NULL,
    [REMARKS]                    VARCHAR (8000) NULL,
    [STATUS]                     VARCHAR (8000) NULL,
    [CREATED_DATE]               DATETIME2 (6)  NULL,
    [UPDATE_DATE]                DATETIME2 (6)  NULL,
    [TWO_FACTOR_AUTH]            VARCHAR (8000) NULL,
    [CREATE_BY]                  VARCHAR (8000) NULL
);


GO