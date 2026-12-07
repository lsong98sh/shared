CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_params] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [PARAM]                 DECIMAL (6)    NULL,
    [PARAM_NAME]            VARCHAR (8000) NULL,
    [CURRENT_VALUE]         VARCHAR (8000) NULL,
    [COMMENTS]              VARCHAR (8000) NULL,
    [MASK]                  VARCHAR (8000) NULL
);


GO