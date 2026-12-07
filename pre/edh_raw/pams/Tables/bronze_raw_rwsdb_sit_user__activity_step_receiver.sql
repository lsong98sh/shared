CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__activity_step_receiver] (
    [id]          BIGINT         NULL,
    [activity_id] BIGINT         NULL,
    [step_id]     BIGINT         NULL,
    [user_code]   VARCHAR (8000) NULL,
    [month]       INT            NULL,
    [status]      VARCHAR (8000) NULL,
    [remarks]     VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL,
    [create_by]   VARCHAR (8000) NULL,
    [update_time] DATETIME2 (6)  NULL,
    [update_by]   VARCHAR (8000) NULL
);


GO