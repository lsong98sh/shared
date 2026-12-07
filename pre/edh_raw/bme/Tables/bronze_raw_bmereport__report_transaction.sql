CREATE TABLE [bme].[bronze_raw_bmereport__report_transaction] (
    [id]                 INT             NULL,
    [transaction_date]   DATETIME2 (6)   NULL,
    [segment]            VARCHAR (8000)  NULL,
    [channel]            VARCHAR (8000)  NULL,
    [theme_park]         VARCHAR (8000)  NULL,
    [theme_park_name]    VARCHAR (8000)  NULL,
    [channel_name]       VARCHAR (8000)  NULL,
    [segment_name]       VARCHAR (8000)  NULL,
    [transaction_number] VARCHAR (8000)  NULL,
    [order_no]           VARCHAR (8000)  NULL,
    [node_no]            VARCHAR (8000)  NULL,
    [plu_code]           VARCHAR (8000)  NULL,
    [plu_description]    VARCHAR (8000)  NULL,
    [quantity]           INT             NULL,
    [offer_code]         VARCHAR (8000)  NULL,
    [offer_description]  VARCHAR (8000)  NULL,
    [price_inc_gst]      DECIMAL (10, 2) NULL,
    [price_exc_gst]      DECIMAL (10, 2) NULL,
    [gst_amount]         DECIMAL (10, 2) NULL,
    [ticket_start_date]  DATETIME2 (6)   NULL,
    [ticket_end_date]    DATETIME2 (6)   NULL,
    [payment_date]       DATETIME2 (6)   NULL,
    [vid]                VARCHAR (8000)  NULL,
    [ticket_status]      VARCHAR (8000)  NULL,
    [ticket_usage_date]  DATETIME2 (6)   NULL,
    [create_by]          VARCHAR (8000)  NULL,
    [create_time]        DATETIME2 (6)   NULL,
    [update_by]          VARCHAR (8000)  NULL,
    [update_time]        DATETIME2 (6)   NULL
);


GO