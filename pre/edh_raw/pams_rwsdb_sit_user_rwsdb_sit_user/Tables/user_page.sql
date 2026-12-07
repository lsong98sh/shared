CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[user_page] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    BIGINT         NULL,
    [PAGE_CODE]             VARCHAR (8000) NULL,
    [PAGE_NAME]             VARCHAR (8000) NULL,
    [PAGE_URL]              VARCHAR (8000) NULL,
    [APP_CODE]              VARCHAR (8000) NULL,
    [PARENT_PAGE_CODE]      VARCHAR (8000) NULL,
    [STATUS]                VARCHAR (8000) NULL,
    [REMARKS]               VARCHAR (8000) NULL,
    [CREATE_DATE]           DATETIME2 (6)  NULL,
    [UPDATE_DATE]           DATETIME2 (6)  NULL
);


GO