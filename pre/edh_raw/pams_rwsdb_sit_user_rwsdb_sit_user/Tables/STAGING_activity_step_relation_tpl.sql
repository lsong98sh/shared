CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[STAGING_activity_step_relation_tpl] (
    [id]                BIGINT         NULL,
    [activity_tpl_code] VARCHAR (8000) NULL,
    [current_step_code] VARCHAR (8000) NULL,
    [pre_step_code]     VARCHAR (8000) NULL,
    [next_step_code]    VARCHAR (8000) NULL,
    [create_time]       DATETIME2 (6)  NULL,
    [update_time]       DATETIME2 (6)  NULL
);


GO