CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_component_priv] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [PRIV_ID]               DECIMAL (6)    NULL,
    [MENU_ID]               DECIMAL (6)    NULL,
    [OBJ_ID]                VARCHAR (8000) NULL
);


GO