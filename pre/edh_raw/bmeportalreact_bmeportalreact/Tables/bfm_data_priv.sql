CREATE TABLE [bmeportalreact_bmeportalreact].[bfm_data_priv] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [DATA_PRIV_ID]          DECIMAL (6)    NULL,
    [DATA_PRIV_NAME]        VARCHAR (8000) NULL,
    [DATA_PRIV_CODE]        VARCHAR (8000) NULL,
    [COMMENTS]              VARCHAR (8000) NULL,
    [DATA_TYPE]             VARCHAR (8000) NULL,
    [DATA_SRC]              VARCHAR (8000) NULL,
    [SP_ID]                 DECIMAL (6)    NULL
);


GO