CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[user_group] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    INT            NULL,
    [group_name]            VARCHAR (8000) NULL,
    [GROUP_TYPE]            INT            NULL,
    [EMAIL]                 VARCHAR (8000) NULL,
    [STATUS]                INT            NULL,
    [CREATOR]               VARCHAR (8000) NULL,
    [CREATOR_ID]            INT            NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL
);


GO