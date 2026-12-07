CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_tfm_sequences] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [SEQUENCE_NAME]         VARCHAR (8000) NULL,
    [INCREMENT_BY]          INT            NULL,
    [CURRENT_VALUE]         BIGINT         NULL,
    [MIN_VALUE]             BIGINT         NULL,
    [MAX_VALUE]             BIGINT         NULL,
    [COMMENTS]              VARCHAR (8000) NULL,
    [CYCLE]                 VARCHAR (8000) NULL
);


GO