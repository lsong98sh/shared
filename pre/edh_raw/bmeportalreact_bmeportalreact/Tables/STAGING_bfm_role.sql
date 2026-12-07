CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_role] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ROLE_ID]               DECIMAL (6)    NULL,
    [ROLE_NAME]             VARCHAR (8000) NULL,
    [COMMENTS]              VARCHAR (8000) NULL,
    [ROLE_CODE]             VARCHAR (8000) NULL,
    [IS_LOCKED]             VARCHAR (8000) NULL
);


GO