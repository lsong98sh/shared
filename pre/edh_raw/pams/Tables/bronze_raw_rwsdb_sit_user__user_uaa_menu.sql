CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_uaa_menu] (
    [ID]               BIGINT         NULL,
    [MENU_NAME]        VARCHAR (8000) NULL,
    [ICON_URL]         VARCHAR (8000) NULL,
    [STATE]            VARCHAR (8000) NULL,
    [STATE_DATE]       DATETIME2 (6)  NULL,
    [MENU_TYPE]        VARCHAR (8000) NULL,
    [URL]              VARCHAR (8000) NULL,
    [CDN_URL]          VARCHAR (8000) NULL,
    [JS_FILE]          VARCHAR (8000) NULL,
    [CSS_FILE]         VARCHAR (8000) NULL,
    [IS_FULL_SCREEN]   VARCHAR (8000) NULL,
    [MENU_CODE]        VARCHAR (8000) NULL,
    [APP_CODE]         VARCHAR (8000) NULL,
    [PARENT_MENU_CODE] VARCHAR (8000) NULL
);


GO