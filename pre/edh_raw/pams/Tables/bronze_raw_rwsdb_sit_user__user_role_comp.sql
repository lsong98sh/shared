CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_role_comp] (
    [ID]          BIGINT         NULL,
    [role_id]     BIGINT         NULL,
    [role_name]   VARCHAR (8000) NULL,
    [role_code]   VARCHAR (8000) NULL,
    [comp_value]  REAL           NULL,
    [create_time] DATETIME2 (6)  NULL,
    [modify_time] DATETIME2 (6)  NULL
);


GO