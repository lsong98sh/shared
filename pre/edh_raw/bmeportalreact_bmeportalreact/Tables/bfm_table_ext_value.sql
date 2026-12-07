CREATE TABLE [bmeportalreact_bmeportalreact].[bfm_table_ext_value] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [VALUE_ID]              DECIMAL (6)    NULL,
    [VALUE_NAME]            VARCHAR (8000) NULL,
    [VALUE_CODE]            VARCHAR (8000) NULL,
    [REF_VALUE_ID]          DECIMAL (6)    NULL,
    [REF_VALUE_CODE]        VARCHAR (8000) NULL,
    [SP_ID]                 DECIMAL (6)    NULL
);


GO