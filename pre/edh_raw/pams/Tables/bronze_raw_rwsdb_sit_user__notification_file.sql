CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__notification_file] (
    [id]               BIGINT         NULL,
    [month]            INT            NULL,
    [type]             VARCHAR (8000) NULL,
    [notification_id]  BIGINT         NULL,
    [file_field]       VARCHAR (8000) NULL,
    [file_name]        VARCHAR (8000) NULL,
    [file_source_name] VARCHAR (8000) NULL,
    [file_path]        VARCHAR (8000) NULL,
    [upload_status]    VARCHAR (8000) NULL,
    [create_by]        VARCHAR (8000) NULL,
    [create_time]      DATETIME2 (6)  NULL,
    [update_by]        VARCHAR (8000) NULL,
    [update_time]      DATETIME2 (6)  NULL
);


GO