CREATE TABLE [bme].[bronze_raw_bmereport__report_package_transaction] (
    [id]                   BIGINT          NULL,
    [location]             VARCHAR (8000)  NULL,
    [marketing_segment]    VARCHAR (8000)  NULL,
    [confirmation_no]      VARCHAR (8000)  NULL,
    [trans_status]         VARCHAR (8000)  NULL,
    [product_no]           VARCHAR (8000)  NULL,
    [product_name]         VARCHAR (8000)  NULL,
    [sales_channel]        VARCHAR (8000)  NULL,
    [channel]              VARCHAR (8000)  NULL,
    [offer_type]           VARCHAR (8000)  NULL,
    [offer_no]             VARCHAR (8000)  NULL,
    [txn_id]               VARCHAR (8000)  NULL,
    [txn_date]             DATETIME2 (6)   NULL,
    [txn_month]            INT             NULL,
    [consumed_date]        DATETIME2 (6)   NULL,
    [consumed_time]        VARCHAR (8000)  NULL,
    [payment_mode]         VARCHAR (8000)  NULL,
    [country_of_residence] VARCHAR (8000)  NULL,
    [promotion_code]       VARCHAR (8000)  NULL,
    [package_code]         VARCHAR (8000)  NULL,
    [package_name]         VARCHAR (8000)  NULL,
    [package_price]        DECIMAL (10, 2) NULL,
    [settlement_type]      VARCHAR (8000)  NULL,
    [product_cost]         DECIMAL (10, 2) NULL,
    [product_type]         VARCHAR (8000)  NULL,
    [product_quantity]     INT             NULL,
    [reservation_type]     VARCHAR (8000)  NULL,
    [create_time]          DATETIME2 (6)   NULL,
    [update_time]          DATETIME2 (6)   NULL
);


GO