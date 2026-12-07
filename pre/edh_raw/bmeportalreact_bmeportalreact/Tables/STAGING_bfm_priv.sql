CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_priv] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [PRIV_ID]               DECIMAL (6)    NULL,
    [PRIV_TYPE]             VARCHAR (8000) NULL,
    [PRIV_CODE]             VARCHAR (8000) NULL,
    [PRIV_NAME]             VARCHAR (8000) NULL,
    [COMMENTS]              VARCHAR (8000) NULL,
    [URL]                   VARCHAR (8000) NULL,
    [STATE]                 VARCHAR (8000) NULL,
    [STATE_DATE]            DATETIME2 (6)  NULL,
    [PRIV_EL]               VARCHAR (8000) NULL,
    [CDN_URL]               VARCHAR (8000) NULL,
    [JS_FILE]               VARCHAR (8000) NULL,
    [CSS_FILE]              VARCHAR (8000) NULL
);


GO