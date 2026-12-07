CREATE TABLE [bmeportalreact_bmeportalreact].[bfm_attr] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ATTR_ID]               DECIMAL (6)    NULL,
    [ATTR_NAME]             VARCHAR (8000) NULL,
    [ATTR_TYPE]             VARCHAR (8000) NULL,
    [OBJ_ATTR_ID]           DECIMAL (6)    NULL,
    [ATTR_CODE]             VARCHAR (8000) NULL,
    [CONFIG_VISIBLE]        VARCHAR (8000) NULL,
    [CSR_VISIBLE]           VARCHAR (8000) NULL,
    [INSTANTIATABLE]        VARCHAR (8000) NULL,
    [SP_ID]                 DECIMAL (6)    NULL
);


GO