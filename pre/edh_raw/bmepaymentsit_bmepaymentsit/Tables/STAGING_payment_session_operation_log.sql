CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_payment_session_operation_log] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    BIGINT         NULL,
    [PAYMENT_ORDER_ID]      BIGINT         NULL,
    [SESSION_ID]            VARCHAR (8000) NULL,
    [OPERATION]             VARCHAR (8000) NULL,
    [RESPONSE]              VARCHAR (8000) NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL
);


GO