CREATE TABLE [bme].[bronze_raw_bmereport__report_common_config20230406] (
    [ID]            BIGINT         NULL,
    [TYPE]          VARCHAR (8000) NULL,
    [TYPE_NAME]     VARCHAR (8000) NULL,
    [SUB_TYPE]      VARCHAR (8000) NULL,
    [SUB_TYPE_NAME] VARCHAR (8000) NULL,
    [FUNC]          VARCHAR (8000) NULL,
    [FUNC_NAME]     VARCHAR (8000) NULL,
    [SUB_FUNC]      VARCHAR (8000) NULL,
    [SUB_FUNC_NAME] VARCHAR (8000) NULL,
    [ITEM]          VARCHAR (8000) NULL,
    [ITEM_NAME]     VARCHAR (8000) NULL,
    [ITEM_VALUE]    VARCHAR (8000) NULL,
    [REMARKS]       VARCHAR (8000) NULL,
    [STAFF_ID]      VARCHAR (8000) NULL,
    [STAFF_NAME]    VARCHAR (8000) NULL,
    [START_TIME]    DATETIME2 (6)  NULL,
    [STATUS]        INT            NULL,
    [END_TIME]      DATETIME2 (6)  NULL,
    [CREATE_TIME]   DATETIME2 (6)  NULL,
    [MODIFY_TIME]   DATETIME2 (6)  NULL
);


GO