CREATE TABLE [bme].[bronze_raw_bmepaymentsit__payment_order_rule] (
    [ID]               BIGINT         NULL,
    [PAYMENT_ORDER_ID] BIGINT         NULL,
    [MONTH]            INT            NULL,
    [RULE_GROUP]       VARCHAR (8000) NULL,
    [RULE_NAME]        VARCHAR (8000) NULL,
    [rule_value]       VARCHAR (8000) NULL,
    [DESCRIPTION]      VARCHAR (8000) NULL,
    [CREATE_TIME]      DATETIME2 (6)  NULL,
    [UPDATE_TIME]      DATETIME2 (6)  NULL
);


GO