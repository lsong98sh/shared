CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_layout_def] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    DECIMAL (6)    NULL,
    [LAYOUT_ID]             DECIMAL (6)    NULL,
    [TITLE]                 VARCHAR (8000) NULL,
    [WIDGETS]               VARCHAR (8000) NULL,
    [STATE]                 VARCHAR (8000) NULL,
    [STATE_DATE]            DATETIME2 (6)  NULL
);


GO