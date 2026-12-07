CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_audit_log] (
    [ID]                   INT            NULL,
    [LOG_SN_ID]            INT            NULL,
    [BUSINESS_TYPE]        VARCHAR (8000) NULL,
    [TYPE]                 VARCHAR (8000) NULL,
    [TYPE_VALUE]           VARCHAR (8000) NULL,
    [SUB_TYPE]             VARCHAR (8000) NULL,
    [SUB_TYPE_VALUE]       VARCHAR (8000) NULL,
    [FUNC]                 VARCHAR (8000) NULL,
    [FUNC_VALUE]           VARCHAR (8000) NULL,
    [SUB_FUNC]             VARCHAR (8000) NULL,
    [SUB_FUNC_VALUE]       VARCHAR (8000) NULL,
    [FIELD_NAME]           VARCHAR (8000) NULL,
    [FIELD_OPERATION_TYPE] VARCHAR (8000) NULL,
    [FIELD_BEFORE_VALUE]   VARCHAR (8000) NULL,
    [FIELD_AFTER_VALUE]    VARCHAR (8000) NULL,
    [STAFF_ID]             VARCHAR (8000) NULL,
    [STAFF_TYPE]           VARCHAR (8000) NULL,
    [STAFF_NAME]           VARCHAR (8000) NULL,
    [AUDIT_ID]             VARCHAR (8000) NULL,
    [TABLE_NAME]           VARCHAR (8000) NULL,
    [TABLE_COLUMN]         VARCHAR (8000) NULL,
    [MONTH]                INT            NULL,
    [CREATE_TIME]          DATETIME2 (6)  NULL
);


GO