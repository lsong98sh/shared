CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_payment_order_append_info] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    BIGINT         NULL,
    [PAYMENT_ORDER_ID]      BIGINT         NULL,
    [MONTH]                 INT            NULL,
    [EMAIL]                 VARCHAR (8000) NULL,
    [PHONE_NUMBER]          VARCHAR (8000) NULL,
    [CHECK_IN_DATE]         VARCHAR (8000) NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL,
    [UPDATE_TIME]           DATETIME2 (6)  NULL,
    [TIMESTAMP]             VARCHAR (8000) NULL,
    [LINK_KEY]              VARCHAR (8000) NULL,
    [CALLBACK_SERVICE]      VARCHAR (8000) NULL
);


GO