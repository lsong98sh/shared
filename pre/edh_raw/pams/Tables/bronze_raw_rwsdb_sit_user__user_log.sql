CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_log] (
    [ID]             INT              NULL,
    [LOG_TYPE]       VARCHAR (8000)   NULL,
    [OPER_USER_CODE] VARCHAR (8000)   NULL,
    [BEFORE_VALUE]   VARBINARY (8000) NULL,
    [AFTER_VALUE]    VARBINARY (8000) NULL,
    [STATUS]         VARCHAR (8000)   NULL,
    [REMARKS]        VARCHAR (8000)   NULL,
    [CREATE_DATE]    DATETIME2 (6)    NULL,
    [UPDATE_DATE]    DATETIME2 (6)    NULL
);


GO