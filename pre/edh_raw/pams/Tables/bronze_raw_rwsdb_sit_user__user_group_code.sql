CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_group_code] (
    [id]           BIGINT         NULL,
    [group_id]     BIGINT         NULL,
    [type]         VARCHAR (8000) NULL,
    [code]         VARCHAR (8000) NULL,
    [created_by]   VARCHAR (8000) NULL,
    [created_time] DATETIME2 (6)  NULL,
    [updated_by]   VARCHAR (8000) NULL,
    [updated_time] DATETIME2 (6)  NULL
);


GO