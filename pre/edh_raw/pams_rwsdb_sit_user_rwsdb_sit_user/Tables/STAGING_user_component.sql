CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[STAGING_user_component] (
    [ID]             BIGINT         NULL,
    [COMPONENT_CODE] VARCHAR (8000) NULL,
    [COMPONENT_NAME] VARCHAR (8000) NULL,
    [APP_CODE]       VARCHAR (8000) NULL,
    [STATUS]         VARCHAR (8000) NULL,
    [REMARKS]        VARCHAR (8000) NULL,
    [CREATE_DATE]    DATETIME2 (6)  NULL,
    [UPDATE_DATE]    DATETIME2 (6)  NULL
);


GO