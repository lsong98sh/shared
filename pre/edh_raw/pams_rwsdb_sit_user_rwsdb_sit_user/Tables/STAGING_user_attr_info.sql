CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[STAGING_user_attr_info] (
    [id]          BIGINT         NULL,
    [user_code]   VARCHAR (8000) NULL,
    [attr_code]   VARCHAR (8000) NULL,
    [attr_value]  VARCHAR (8000) NULL,
    [status]      VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL,
    [operator_id] VARCHAR (8000) NULL,
    [title]       VARCHAR (8000) NULL,
    [employee_id] VARCHAR (8000) NULL
);


GO