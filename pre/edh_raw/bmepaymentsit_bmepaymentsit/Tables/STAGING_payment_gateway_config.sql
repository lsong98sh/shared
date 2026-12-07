CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_payment_gateway_config] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    BIGINT         NULL,
    [CARD_TYPE]             VARCHAR (8000) NULL,
    [MERCHANT_ID]           VARCHAR (8000) NULL,
    [PAYMENT_GATEWAY]       VARCHAR (8000) NULL,
    [STATUS]                INT            NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL,
    [UPDATE_TIME]           DATETIME2 (6)  NULL,
    [SOURCE]                VARCHAR (8000) NULL,
    [ENABLE_3DS]            VARCHAR (8000) NULL,
    [ACTION]                VARCHAR (8000) NULL,
    [SUPPRESS_TICKETS]      VARCHAR (8000) NULL,
    [REMARK]                VARCHAR (8000) NULL
);


GO