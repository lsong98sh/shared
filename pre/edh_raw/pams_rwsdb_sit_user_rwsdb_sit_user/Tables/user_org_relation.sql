CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[user_org_relation] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ORG_CODE]              VARCHAR (8000) NULL,
    [PARENT_ORG_CODE]       VARCHAR (8000) NULL,
    [ROOT_CODE]             VARCHAR (8000) NULL,
    [SEQ]                   INT            NULL
);


GO