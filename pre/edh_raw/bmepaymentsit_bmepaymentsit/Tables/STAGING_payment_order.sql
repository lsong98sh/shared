CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_payment_order] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    BIGINT         NULL,
    [EXTERNAL_ORDER_NO]     VARCHAR (8000) NULL,
    [SOURCE]                VARCHAR (8000) NULL,
    [MONTH]                 INT            NULL,
    [MEMBER_NO]             VARCHAR (8000) NULL,
    [MEMBER_TYPE]           VARCHAR (8000) NULL,
    [PAYMENT_STATUS]        INT            NULL,
    [PAYMENT_DESC]          VARCHAR (8000) NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL,
    [UPDATE_TIME]           DATETIME2 (6)  NULL,
    [TRANSACTION_TYPE]      VARCHAR (8000) NULL,
    [ALIAS_ORDER_ID]        VARCHAR (8000) NULL,
    [brand]                 VARCHAR (8000) NULL
);


GO