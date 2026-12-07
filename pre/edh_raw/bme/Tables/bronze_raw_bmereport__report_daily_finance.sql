CREATE TABLE [bme].[bronze_raw_bmereport__report_daily_finance] (
    [id]                      BIGINT          NULL,
    [login_id]                VARCHAR (8000)  NULL,
    [trans_status]            VARCHAR (8000)  NULL,
    [confirmation_no]         VARCHAR (8000)  NULL,
    [payment_confirmation_no] VARCHAR (8000)  NULL,
    [txn_id]                  VARCHAR (8000)  NULL,
    [trans_date_time]         DATETIME2 (6)   NULL,
    [trans_date]              DATETIME2 (6)   NULL,
    [trans_modify_date]       DATETIME2 (6)   NULL,
    [trans_month]             INT             NULL,
    [trans_modify_month]      INT             NULL,
    [trans_time]              VARCHAR (8000)  NULL,
    [guest_name]              VARCHAR (8000)  NULL,
    [nationality]             VARCHAR (8000)  NULL,
    [payment_mode]            VARCHAR (8000)  NULL,
    [settlement_type]         VARCHAR (8000)  NULL,
    [total_amount]            DECIMAL (10, 2) NULL,
    [order_item_id]           VARCHAR (8000)  NULL,
    [ticket_type]             VARCHAR (8000)  NULL,
    [quantity]                INT             NULL,
    [product_no]              VARCHAR (8000)  NULL,
    [product]                 VARCHAR (8000)  NULL,
    [sales_channel]           VARCHAR (8000)  NULL,
    [channel]                 VARCHAR (8000)  NULL,
    [reservation_type]        VARCHAR (8000)  NULL,
    [create_time]             DATETIME2 (6)   NULL,
    [update_time]             DATETIME2 (6)   NULL
);


GO