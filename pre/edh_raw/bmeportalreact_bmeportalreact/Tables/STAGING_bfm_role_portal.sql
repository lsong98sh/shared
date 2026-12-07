CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_role_portal] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ROLE_ID]               DECIMAL (6)    NULL,
    [PORTAL_ID]             DECIMAL (6)    NULL,
    [STATE]                 VARCHAR (8000) NULL,
    [STATE_DATE]            DATETIME2 (6)  NULL
);


GO