CREATE TABLE [bme].[bronze_raw_bmeportalreact__bfm_menu_favorite] (
    [MENU_FAV_ID]     DECIMAL (6)    NULL,
    [ALIAS]           VARCHAR (8000) NULL,
    [MENU_ID]         DECIMAL (6)    NULL,
    [USER_ID]         DECIMAL (9)    NULL,
    [PORTAL_ID]       DECIMAL (6)    NULL,
    [SEQ]             DECIMAL (6)    NULL,
    [STATE]           VARCHAR (8000) NULL,
    [STATE_DATE]      DATETIME2 (6)  NULL,
    [IS_DEFAULT_OPEN] VARCHAR (8000) NULL
);


GO