CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_progressive_audit_log] (
    [id]                BIGINT         NULL,
    [table_name]        VARCHAR (8000) NULL,
    [field_name]        VARCHAR (8000) NULL,
    [value]             VARCHAR (8000) NULL,
    [creator]           VARCHAR (8000) NULL,
    [create_time]       DATETIME2 (6)  NULL,
    [modifier]          VARCHAR (8000) NULL,
    [modify_time]       DATETIME2 (6)  NULL,
    [action]            VARCHAR (8000) NULL,
    [trace_id]          VARCHAR (8000) NULL,
    [uri]               VARCHAR (8000) NULL,
    [record_identifier] VARCHAR (8000) NULL
);


GO