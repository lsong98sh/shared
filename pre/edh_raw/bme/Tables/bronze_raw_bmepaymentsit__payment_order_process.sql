CREATE TABLE [bme].[bronze_raw_bmepaymentsit__payment_order_process] (
    [ID]               BIGINT         NULL,
    [PAYMENT_ORDER_ID] BIGINT         NULL,
    [TIMESTAMP]        VARCHAR (8000) NULL,
    [TYPE]             VARCHAR (8000) NULL,
    [MONTH]            INT            NULL,
    [CREATE_TIME]      DATETIME2 (6)  NULL
);


GO