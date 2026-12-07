CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_payment_common_config] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    INT            NULL,
    [TYPE]                  VARCHAR (8000) NULL,
    [TYPE_NAME]             VARCHAR (8000) NULL,
    [SUB_TYPE]              VARCHAR (8000) NULL,
    [SUB_TYPE_NAME]         VARCHAR (8000) NULL,
    [FUNC]                  VARCHAR (8000) NULL,
    [FUNC_NAME]             VARCHAR (8000) NULL,
    [SUB_FUNC]              VARCHAR (8000) NULL,
    [SUB_FUN_NAME]          VARCHAR (8000) NULL,
    [ITEM]                  VARCHAR (8000) NULL,
    [ITEM_NAME]             VARCHAR (8000) NULL,
    [ITEM_VALUE]            VARCHAR (8000) NULL,
    [REMARKS]               VARCHAR (8000) NULL,
    [STUFF_ID]              VARCHAR (8000) NULL,
    [START_TIME]            DATETIME2 (6)  NULL,
    [END_TIME]              DATETIME2 (6)  NULL,
    [STATUS]                INT            NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL,
    [MODIFY_TIME]           DATETIME2 (6)  NULL
);


GO