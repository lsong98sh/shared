CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__notification_target] (
    [id]                BIGINT         NULL,
    [month]             INT            NULL,
    [notification_id]   BIGINT         NULL,
    [notification_Type] VARCHAR (8000) NULL,
    [target_type]       VARCHAR (8000) NULL,
    [target_obj]        VARCHAR (8000) NULL,
    [target_obj_name]   VARCHAR (8000) NULL
);


GO