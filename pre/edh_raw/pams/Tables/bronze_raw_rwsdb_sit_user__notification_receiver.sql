CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__notification_receiver] (
    [id]              BIGINT         NULL,
    [month]           INT            NULL,
    [notification_id] BIGINT         NULL,
    [user_code]       VARCHAR (8000) NULL,
    [publish_time]    DATETIME2 (6)  NULL,
    [status]          VARCHAR (8000) NULL,
    [update_time]     DATETIME2 (6)  NULL
);


GO