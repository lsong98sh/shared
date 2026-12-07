CREATE TABLE [bmeportalreact_bmeportalreact].[maintenance_remind] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [REMIND_ID]             DECIMAL (9)    NULL,
    [CONTENT]               VARCHAR (8000) NULL,
    [START_DATE]            DATETIME2 (6)  NULL,
    [END_DATE]              DATETIME2 (6)  NULL,
    [CREATE_DATE]           DATETIME2 (6)  NULL,
    [STATE_DATE]            DATETIME2 (6)  NULL,
    [STATE]                 VARCHAR (8000) NULL,
    [UPGRADE_START_TIME]    DATETIME2 (6)  NULL,
    [UPGRADE_END_TIME]      DATETIME2 (6)  NULL
);


GO