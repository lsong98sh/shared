CREATE TABLE [bme].[bronze_raw_bmereport__report_ta_ar_account_balance_detail_ta] (
    [id]                        BIGINT          NULL,
    [transaction_date]          DATETIME2 (6)   NULL,
    [transaction_month]         INT             NULL,
    [transaction_type]          VARCHAR (8000)  NULL,
    [invoice_date]              DATETIME2 (6)   NULL,
    [invoice_number]            VARCHAR (8000)  NULL,
    [pams_order_no]             VARCHAR (8000)  NULL,
    [invoice_amount_exc_gst]    DECIMAL (20, 2) NULL,
    [invoice_gst_amount]        DECIMAL (20, 2) NULL,
    [invoice_amount_inc_gst]    DECIMAL (20, 2) NULL,
    [ta_reference_no]           VARCHAR (8000)  NULL,
    [main_ta_id]                BIGINT          NULL,
    [create_time]               DATETIME2 (6)   NULL,
    [update_time]               DATETIME2 (6)   NULL,
    [commission_amount_exc_gst] DECIMAL (20, 2) NULL,
    [commission_gst_amount]     DECIMAL (20, 2) NULL,
    [commission_amount_inc_gst] DECIMAL (20, 2) NULL,
    [opening_balance]           DECIMAL (20, 2) NULL,
    [payment]                   DECIMAL (20, 2) NULL,
    [closing_balance]           DECIMAL (20, 2) NULL,
    [threshold]                 DECIMAL (20, 2) NULL,
    [credit_limit]              DECIMAL (20, 2) NULL,
    [customer_name]             VARCHAR (8000)  NULL,
    [pams_customer_id]          VARCHAR (8000)  NULL,
    [sales_update]              DECIMAL (20, 2) NULL,
    [account_book_flow_id]      BIGINT          NULL,
    [relation_no]               VARCHAR (8000)  NULL,
    [gst_rate]                  VARCHAR (8000)  NULL
);


GO