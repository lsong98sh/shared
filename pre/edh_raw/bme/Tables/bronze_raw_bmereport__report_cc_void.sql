CREATE TABLE [bme].[bronze_raw_bmereport__report_cc_void] (
    [id]                  BIGINT          NULL,
    [location]            VARCHAR (8000)  NULL,
    [marketing_segment]   VARCHAR (8000)  NULL,
    [confirmation_no]     VARCHAR (8000)  NULL,
    [trans_status]        VARCHAR (8000)  NULL,
    [payment_status]      VARCHAR (8000)  NULL,
    [product_no]          VARCHAR (8000)  NULL,
    [product_type]        VARCHAR (8000)  NULL,
    [type]                VARCHAR (8000)  NULL,
    [product_name]        VARCHAR (8000)  NULL,
    [product_description] VARCHAR (8000)  NULL,
    [void_reason]         VARCHAR (8000)  NULL,
    [void_remark]         VARCHAR (8000)  NULL,
    [sales_channel]       VARCHAR (8000)  NULL,
    [channel]             VARCHAR (8000)  NULL,
    [offer_type]          VARCHAR (8000)  NULL,
    [offer_no]            VARCHAR (8000)  NULL,
    [txn_id]              VARCHAR (8000)  NULL,
    [txn_date]            DATETIME2 (6)   NULL,
    [txn_month]           INT             NULL,
    [payment_mode]        VARCHAR (8000)  NULL,
    [settlement_type]     VARCHAR (8000)  NULL,
    [total_amount]        DECIMAL (10, 2) NULL,
    [reservation_type]    VARCHAR (8000)  NULL,
    [created_by]          VARCHAR (8000)  NULL,
    [last_modified_by]    VARCHAR (8000)  NULL,
    [create_time]         DATETIME2 (6)   NULL,
    [update_time]         DATETIME2 (6)   NULL
);


GO