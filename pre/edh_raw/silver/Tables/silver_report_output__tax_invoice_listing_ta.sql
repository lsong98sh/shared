CREATE TABLE [silver].[silver_report_output__tax_invoice_listing_ta] (
    [invoice_date]             DATETIME2 (6)   NULL,
    [invoice_number]           VARCHAR (8000)  NULL,
    [invoice_amount_exc_gst]   DECIMAL (23, 2) NULL,
    [gst_amount]               DECIMAL (23, 2) NULL,
    [invoice_amount_inc_gst]   DECIMAL (23, 2) NULL,
    [payment_date]             DATETIME2 (6)   NULL,
    [payment_month]            VARCHAR (8000)  NULL,
    [payment_type]             VARCHAR (8000)  NULL,
    [payment_id]               VARCHAR (8000)  NULL,
    [payment_reference_id]     VARCHAR (8000)  NULL,
    [main_ta_id]               BIGINT          NULL,
    [create_time]              DATETIME2 (6)   NULL,
    [update_time]              DATETIME2 (6)   NULL,
    [type]                     VARCHAR (8000)  NULL,
    [customer_name]            VARCHAR (8000)  NULL,
    [pams_customer_id]         BIGINT          NULL,
    [item_description]         VARCHAR (8000)  NULL,
    [gst_code]                 VARCHAR (8000)  NULL,
    [incentive_amount_exc_gst] DECIMAL (23, 2) NULL,
    [incentive_gst_amount]     DECIMAL (23, 2) NULL,
    [incentive_amount_inc_gst] DECIMAL (23, 2) NULL,
    [account_book_flow_id]     BIGINT          NULL
);


GO