CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_payment_donation] (
    [framework_source_name] VARCHAR (8000)  NULL,
    [framework_created_eid] BIGINT          NULL,
    [framework_updated_eid] BIGINT          NULL,
    [framework_updated_at]  DATETIME2 (6)   NULL,
    [ID]                    DECIMAL (20)    NULL,
    [EXTERNAL_ORDER_NO]     VARCHAR (8000)  NULL,
    [MERCHANT_ACCOUNT]      VARCHAR (8000)  NULL,
    [CAMPAIGN_ID]           VARCHAR (8000)  NULL,
    [PSP_REFERENCE]         VARCHAR (8000)  NULL,
    [RESULT_CODE]           VARCHAR (8000)  NULL,
    [AMOUNT]                DECIMAL (10, 2) NULL,
    [ERR_MSG]               VARCHAR (8000)  NULL,
    [ADD_TIME]              DATETIME2 (6)   NULL
);


GO