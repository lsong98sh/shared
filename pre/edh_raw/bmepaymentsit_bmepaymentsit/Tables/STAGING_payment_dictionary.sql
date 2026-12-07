CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_payment_dictionary] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    BIGINT         NULL,
    [DICT_TYPE]             VARCHAR (8000) NULL,
    [DICT_TYPE_NAME]        VARCHAR (8000) NULL,
    [DICT_SUB_TYPE]         VARCHAR (8000) NULL,
    [DICT_SUB_TYPE_NAME]    VARCHAR (8000) NULL,
    [DICT_ID]               VARCHAR (8000) NULL,
    [DICT_NAME]             VARCHAR (8000) NULL,
    [STATUS]                VARCHAR (8000) NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL
);


GO