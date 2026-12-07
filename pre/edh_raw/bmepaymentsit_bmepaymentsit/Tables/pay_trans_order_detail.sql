CREATE TABLE [bmepaymentsit_bmepaymentsit].[pay_trans_order_detail] (
    [framework_source_name] VARCHAR (8000)  NULL,
    [framework_created_eid] BIGINT          NULL,
    [framework_updated_eid] BIGINT          NULL,
    [framework_updated_at]  DATETIME2 (6)   NULL,
    [ID]                    BIGINT          NULL,
    [PAYMENT_NO]            VARCHAR (8000)  NULL,
    [ORDER_NO]              VARCHAR (8000)  NULL,
    [TRANS_MONTH]           INT             NULL,
    [PAYMENT_AMOUNT]        DECIMAL (13, 2) NULL,
    [PAYMENT_CURRENCY]      VARCHAR (8000)  NULL,
    [PAYMENT_CHANNEL]       VARCHAR (8000)  NULL,
    [PAYMENT_TIME]          DATETIME2 (6)   NULL,
    [CHANNEL_TXN_ID]        VARCHAR (8000)  NULL,
    [CHANNEL_TXN_TIME]      DATETIME2 (6)   NULL,
    [CHANNEL_STATUS]        VARCHAR (8000)  NULL,
    [CREATE_TIME]           DATETIME2 (6)   NULL,
    [UPDATE_TIME]           DATETIME2 (6)   NULL
);


GO