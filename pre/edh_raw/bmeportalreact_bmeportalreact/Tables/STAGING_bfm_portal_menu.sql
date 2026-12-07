CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_portal_menu] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [PORTAL_ID]             DECIMAL (6)    NULL,
    [TYPE]                  VARCHAR (8000) NULL,
    [PARTY_ID]              DECIMAL (6)    NULL,
    [PARENT_ID]             DECIMAL (6)    NULL,
    [SEQ]                   DECIMAL (6)    NULL,
    [STATE]                 VARCHAR (8000) NULL,
    [STATE_DATE]            DATETIME2 (6)  NULL
);


GO