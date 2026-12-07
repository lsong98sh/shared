CREATE TABLE [bme].[bronze_raw_bmereport__report_ta_ar_account_balance_summary] (
    [id]                      BIGINT          NULL,
    [transaction_date]        DATETIME2 (6)   NULL,
    [transaction_month]       INT             NULL,
    [category_type]           VARCHAR (8000)  NULL,
    [category_name]           VARCHAR (8000)  NULL,
    [customer_group]          VARCHAR (8000)  NULL,
    [customer_group_name]     VARCHAR (8000)  NULL,
    [customer_name]           VARCHAR (8000)  NULL,
    [people_soft_customer_id] VARCHAR (8000)  NULL,
    [pams_customer_id]        VARCHAR (8000)  NULL,
    [opening_balance]         DECIMAL (20, 2) NULL,
    [payment]                 DECIMAL (20, 2) NULL,
    [utilized_amount]         DECIMAL (20, 2) NULL,
    [closing_balance]         DECIMAL (20, 2) NULL,
    [threshold]               DECIMAL (20, 2) NULL,
    [credit_limit]            DECIMAL (20, 2) NULL,
    [main_ta_id]              BIGINT          NULL,
    [create_time]             DATETIME2 (6)   NULL,
    [update_time]             DATETIME2 (6)   NULL,
    [sales_update]            DECIMAL (20, 2) NULL
);


GO