CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__activity_step] (
    [id]            BIGINT         NULL,
    [step_tpl_code] VARCHAR (8000) NULL,
    [activity_id]   BIGINT         NULL,
    [month]         INT            NULL,
    [remarks]       VARCHAR (8000) NULL,
    [status]        VARCHAR (8000) NULL,
    [create_time]   DATETIME2 (6)  NULL,
    [create_by]     VARCHAR (8000) NULL,
    [update_time]   DATETIME2 (6)  NULL,
    [update_by]     VARCHAR (8000) NULL,
    [payload]       VARCHAR (8000) NULL
);


GO