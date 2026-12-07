CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[STAGING_user_menu] (
    [ID]               BIGINT         NULL,
    [MENU_CODE]        VARCHAR (8000) NULL,
    [MENU_NAME]        VARCHAR (8000) NULL,
    [MENU_TYPE]        VARCHAR (8000) NULL,
    [ICON_URL]         VARCHAR (8000) NULL,
    [APP_CODE]         VARCHAR (8000) NULL,
    [PARENT_MENU_CODE] VARCHAR (8000) NULL,
    [SEQ]              INT            NULL,
    [STATUS]           VARCHAR (8000) NULL,
    [REMARKS]          VARCHAR (8000) NULL,
    [CREATE_DATE]      DATETIME2 (6)  NULL,
    [UPDATE_DATE]      DATETIME2 (6)  NULL
);


GO