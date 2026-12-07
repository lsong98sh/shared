CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[STAGING_user_org] (
    [ID]           BIGINT         NULL,
    [CODE]         VARCHAR (8000) NULL,
    [ORG_TYPE]     VARCHAR (8000) NULL,
    [ORG_NAME]     VARCHAR (8000) NULL,
    [COMPANY_ID]   BIGINT         NULL,
    [COMPANY_TYPE] VARCHAR (8000) NULL,
    [STATUS]       VARCHAR (8000) NULL,
    [CREATED_TIME] DATETIME2 (6)  NULL,
    [UPDATE_TIME]  DATETIME2 (6)  NULL
);


GO