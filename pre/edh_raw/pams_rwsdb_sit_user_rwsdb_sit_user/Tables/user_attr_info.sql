CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[user_attr_info] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [id]                    BIGINT         NULL,
    [user_code]             VARCHAR (8000) NULL,
    [attr_code]             VARCHAR (8000) NULL,
    [attr_value]            VARCHAR (8000) NULL,
    [status]                VARCHAR (8000) NULL,
    [create_time]           DATETIME2 (6)  NULL,
    [update_time]           DATETIME2 (6)  NULL,
    [operator_id]           VARCHAR (8000) NULL,
    [title]                 VARCHAR (8000) NULL,
    [employee_id]           VARCHAR (8000) NULL
);


GO