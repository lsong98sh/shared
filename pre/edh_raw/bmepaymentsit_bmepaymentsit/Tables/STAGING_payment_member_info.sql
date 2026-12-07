CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_payment_member_info] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    BIGINT         NULL,
    [MEMBER_TYPE]           VARCHAR (8000) NULL,
    [MEMBER_NO]             VARCHAR (8000) NULL,
    [MPGS_TOKEN]            VARCHAR (8000) NULL,
    [CARD_TYPE]             VARCHAR (8000) NULL,
    [MASKED_CARD]           VARCHAR (8000) NULL,
    [EXPIRY_DATE]           VARCHAR (8000) NULL,
    [CARD_HOLDER_NAME]      VARCHAR (8000) NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL,
    [UPDATE_TIME]           DATETIME2 (6)  NULL
);


GO