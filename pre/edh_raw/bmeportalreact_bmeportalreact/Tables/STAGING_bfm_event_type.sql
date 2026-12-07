CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_event_type] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [EVENT_TYPE]            VARCHAR (8000) NULL,
    [EVENT_SRC_CODE]        VARCHAR (8000) NULL,
    [COMMENTS]              VARCHAR (8000) NULL
);


GO