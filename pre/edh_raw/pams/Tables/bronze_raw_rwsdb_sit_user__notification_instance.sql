CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__notification_instance] (
    [id]            BIGINT         NULL,
    [month]         INT            NULL,
    [type]          VARCHAR (8000) NULL,
    [title]         VARCHAR (8000) NULL,
    [content]       VARCHAR (8000) NULL,
    [dynamic_flag]  VARCHAR (8000) NULL,
    [business_id]   VARCHAR (8000) NULL,
    [status]        VARCHAR (8000) NULL,
    [popup_type]    VARCHAR (8000) NULL,
    [create_by]     VARCHAR (8000) NULL,
    [create_time]   DATETIME2 (6)  NULL,
    [update_by]     VARCHAR (8000) NULL,
    [update_time]   DATETIME2 (6)  NULL,
    [schedule_date] DATETIME2 (6)  NULL
);


GO