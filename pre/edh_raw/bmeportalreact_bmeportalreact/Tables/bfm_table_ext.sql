CREATE TABLE [bmeportalreact_bmeportalreact].[bfm_table_ext] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [TABLE_NAME]            VARCHAR (8000) NULL,
    [COLUMN_NAME]           VARCHAR (8000) NULL,
    [EXT_CODE]              VARCHAR (8000) NULL,
    [VALUE_ID]              DECIMAL (6)    NULL,
    [INPUT_TYPE]            VARCHAR (8000) NULL,
    [MIN_LENGTH]            DECIMAL (6)    NULL,
    [MAX_LENGTH]            DECIMAL (6)    NULL,
    [NULL_ABLE]             VARCHAR (8000) NULL,
    [DISPLAY_NAME]          VARCHAR (8000) NULL,
    [COLUMN_TYPE]           VARCHAR (8000) NULL,
    [COMMENTS]              VARCHAR (8000) NULL,
    [DISPLAY_ORDER]         DECIMAL (6)    NULL,
    [IS_SYNC_ATTR]          VARCHAR (8000) NULL,
    [SP_ID]                 DECIMAL (6)    NULL
);


GO