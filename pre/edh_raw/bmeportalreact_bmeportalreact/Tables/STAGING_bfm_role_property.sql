CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_role_property] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    INT            NULL,
    [ROLE_ID]               DECIMAL (6)    NULL,
    [session_time]          DECIMAL (10)   NULL,
    [two_factor_auth]       VARCHAR (8000) NULL
);


GO