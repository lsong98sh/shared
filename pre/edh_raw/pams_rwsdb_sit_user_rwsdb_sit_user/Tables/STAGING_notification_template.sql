CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[STAGING_notification_template] (
    [id]          BIGINT         NULL,
    [month]       INT            NULL,
    [type]        VARCHAR (8000) NULL,
    [title]       VARCHAR (8000) NULL,
    [content]     VARCHAR (8000) NULL,
    [create_by]   VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL
);


GO