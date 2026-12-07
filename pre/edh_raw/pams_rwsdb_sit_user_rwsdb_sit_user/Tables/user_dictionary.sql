CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[user_dictionary] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [id]                    BIGINT         NULL,
    [parent_id]             BIGINT         NULL,
    [dic_type]              INT            NULL,
    [dic_name]              VARCHAR (8000) NULL,
    [dic_value]             VARCHAR (8000) NULL,
    [status]                INT            NULL,
    [comments]              VARCHAR (8000) NULL
);


GO