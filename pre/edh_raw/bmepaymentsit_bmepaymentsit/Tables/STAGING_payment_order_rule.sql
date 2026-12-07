CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_payment_order_rule] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    BIGINT         NULL,
    [PAYMENT_ORDER_ID]      BIGINT         NULL,
    [MONTH]                 INT            NULL,
    [RULE_GROUP]            VARCHAR (8000) NULL,
    [RULE_NAME]             VARCHAR (8000) NULL,
    [rule_value]            VARCHAR (8000) NULL,
    [DESCRIPTION]           VARCHAR (8000) NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL,
    [UPDATE_TIME]           DATETIME2 (6)  NULL
);


GO