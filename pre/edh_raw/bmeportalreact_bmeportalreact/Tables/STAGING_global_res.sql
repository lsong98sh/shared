CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_global_res] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [LANGUAGE]              VARCHAR (8000) NULL,
    [RES_OBJECT_ID]         DECIMAL (6)    NULL,
    [ENG_HASH_VALUE]        VARCHAR (8000) NULL,
    [VALUE]                 VARCHAR (8000) NULL,
    [DOMAIN]                VARCHAR (8000) NULL
);


GO