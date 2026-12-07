CREATE TABLE [silver].[silver_report_output__ar_account_balance_summary] (
    [transaction_date]        DATE            NULL,
    [transaction_month]       VARCHAR (8000)  NULL,
    [customer_name]           VARCHAR (8000)  NULL,
    [customer_group]          VARCHAR (8000)  NULL,
    [customer_group_name]     VARCHAR (8000)  NULL,
    [category_type]           VARCHAR (8000)  NULL,
    [category_name]           VARCHAR (8000)  NULL,
    [people_soft_customer_id] VARCHAR (8000)  NULL,
    [pams_customer_id]        BIGINT          NULL,
    [opening_balance]         DECIMAL (23, 2) NULL,
    [payment]                 DECIMAL (33, 2) NULL,
    [utilized_amount]         DECIMAL (35, 2) NULL,
    [closing_balance]         DECIMAL (23, 2) NULL,
    [threshold]               VARCHAR (8000)  NULL,
    [credit_limit]            VARCHAR (8000)  NULL,
    [main_ta_id]              BIGINT          NULL,
    [create_time]             DATETIME2 (6)   NULL,
    [update_time]             DATETIME2 (6)   NULL,
    [Sales_Update]            DECIMAL (34, 2) NULL
);


GO