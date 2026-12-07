CREATE TABLE [bmeportalreact_bmeportalreact].[bfm_user_grid] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [USER_ID]               DECIMAL (9)    NULL,
    [MENU_ID]               DECIMAL (6)    NULL,
    [GRID_ID]               VARCHAR (8000) NULL,
    [GRID_COLUMNS]          VARCHAR (8000) NULL,
    [STATE_DATE]            DATETIME2 (6)  NULL
);


GO