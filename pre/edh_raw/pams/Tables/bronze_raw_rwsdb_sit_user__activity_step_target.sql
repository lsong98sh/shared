CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__activity_step_target] (
    [id]              BIGINT         NULL,
    [activity_id]     BIGINT         NULL,
    [step_id]         BIGINT         NULL,
    [month]           INT            NULL,
    [target_type]     VARCHAR (8000) NULL,
    [target_obj]      VARCHAR (8000) NULL,
    [target_obj_name] VARCHAR (8000) NULL
);


GO