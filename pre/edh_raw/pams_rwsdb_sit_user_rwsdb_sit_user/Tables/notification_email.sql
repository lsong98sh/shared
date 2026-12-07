CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[notification_email] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [id]                    BIGINT         NULL,
    [month]                 INT            NULL,
    [type]                  VARCHAR (8000) NULL,
    [email]                 VARCHAR (8000) NULL,
    [email_template]        VARCHAR (8000) NULL,
    [title]                 VARCHAR (8000) NULL,
    [content]               VARCHAR (8000) NULL,
    [remarks]               VARCHAR (8000) NULL,
    [status]                VARCHAR (8000) NULL,
    [create_by]             VARCHAR (8000) NULL,
    [create_time]           DATETIME2 (6)  NULL,
    [update_by]             VARCHAR (8000) NULL,
    [update_time]           DATETIME2 (6)  NULL
);


GO