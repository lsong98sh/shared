CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_portlets] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [PORTLET_ID]            DECIMAL (6)    NULL,
    [TYPE_ID]               DECIMAL (6)    NULL,
    [PORTLET_NAME]          VARCHAR (8000) NULL,
    [DEFAULT_TITLE]         VARCHAR (8000) NULL,
    [DEFAULT_PARAM]         VARCHAR (8000) NULL,
    [SHOW_HEADER]           VARCHAR (8000) NULL,
    [IS_PUBLIC]             VARCHAR (8000) NULL,
    [MAXABLE]               VARCHAR (8000) NULL,
    [COLLAPSABLE]           VARCHAR (8000) NULL,
    [SETTABLE]              VARCHAR (8000) NULL,
    [REFRESHABLE]           VARCHAR (8000) NULL,
    [CLOSABLE]              VARCHAR (8000) NULL,
    [STATE]                 VARCHAR (8000) NULL,
    [STATE_DATE]            DATETIME2 (6)  NULL,
    [ICON]                  VARCHAR (8000) NULL
);


GO