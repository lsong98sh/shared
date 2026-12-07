CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_uaa_log] (
    [LOG_ID]         INT              NULL,
    [LOG_TYPE]       INT              NULL,
    [LOG_TIME]       DATETIME2 (6)    NULL,
    [OPER_USER_CODE] VARCHAR (8000)   NULL,
    [BEFORE_VALUE]   VARBINARY (8000) NULL,
    [AFTER_VALUE]    VARBINARY (8000) NULL,
    [STATE]          VARCHAR (8000)   NULL,
    [COMMENT]        VARCHAR (8000)   NULL
);


GO