CREATE TABLE [bme].[bronze_raw_bmepaymentsit__payment_session_operation_log] (
    [ID]               BIGINT         NULL,
    [PAYMENT_ORDER_ID] BIGINT         NULL,
    [SESSION_ID]       VARCHAR (8000) NULL,
    [OPERATION]        VARCHAR (8000) NULL,
    [RESPONSE]         VARCHAR (8000) NULL,
    [CREATE_TIME]      DATETIME2 (6)  NULL
);


GO