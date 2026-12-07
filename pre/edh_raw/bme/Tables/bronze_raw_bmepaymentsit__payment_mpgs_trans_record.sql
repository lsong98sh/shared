CREATE TABLE [bme].[bronze_raw_bmepaymentsit__payment_mpgs_trans_record] (
    [ID]                   BIGINT          NULL,
    [PAYMENT_ORDER_ID]     INT             NULL,
    [PAYMENT_SUB_ORDER_ID] BIGINT          NULL,
    [MPGS_ORDER_ID]        VARCHAR (8000)  NULL,
    [TRANSACTION_ID]       VARCHAR (8000)  NULL,
    [TRANSACTION_TYPE]     VARCHAR (8000)  NULL,
    [PAYMENT_GATEWAY_ID]   VARCHAR (8000)  NULL,
    [MONTH]                INT             NULL,
    [CREATE_TIME]          DATETIME2 (6)   NULL,
    [RESULT]               VARCHAR (8000)  NULL,
    [AMOUNT]               DECIMAL (18, 2) NULL,
    [CURRENCY]             VARCHAR (8000)  NULL
);


GO