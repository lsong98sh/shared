CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__activity] (
    [id]                BIGINT         NULL,
    [activity_tpl_code] VARCHAR (8000) NULL,
    [month]             INT            NULL,
    [content]           VARCHAR (8000) NULL,
    [remarks]           VARCHAR (8000) NULL,
    [status]            VARCHAR (8000) NULL,
    [business_id]       VARCHAR (8000) NULL,
    [allow_restart]     SMALLINT       NULL,
    [create_time]       DATETIME2 (6)  NULL,
    [create_by]         VARCHAR (8000) NULL,
    [update_time]       DATETIME2 (6)  NULL,
    [update_by]         VARCHAR (8000) NULL
);


GO