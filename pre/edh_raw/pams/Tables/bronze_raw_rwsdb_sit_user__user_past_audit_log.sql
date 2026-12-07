CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_past_audit_log] (
    [id]             BIGINT         NULL,
    [value]          VARCHAR (8000) NULL,
    [modifier]       VARCHAR (8000) NULL,
    [modify_time]    DATETIME2 (6)  NULL,
    [action]         VARCHAR (8000) NULL,
    [trace_id]       VARCHAR (8000) NULL,
    [uri]            VARCHAR (8000) NULL,
    [progressive_id] BIGINT         NULL,
    [PATH]           BIGINT         NULL
);


GO