CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_notification] (
    [id]          BIGINT           NULL,
    [SUBJECT]     VARCHAR (8000)   NULL,
    [content]     VARBINARY (8000) NULL,
    [USER_ID]     BIGINT           NULL,
    [STATE]       VARCHAR (8000)   NULL,
    [CREATE_TIME] DATETIME2 (6)    NULL,
    [MODIFY_TIME] DATETIME2 (6)    NULL,
    [MONTH]       INT              NULL
);


GO