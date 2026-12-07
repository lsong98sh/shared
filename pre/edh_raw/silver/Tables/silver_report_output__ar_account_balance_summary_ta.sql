CREATE TABLE [silver].[silver_report_output__ar_account_balance_summary_ta] (
    [transaction_date]  DATE            NULL,
    [transaction_month] VARCHAR (8000)  NULL,
    [opening_balance]   DECIMAL (23, 2) NULL,
    [payment]           DECIMAL (33, 2) NULL,
    [utilized_amount]   DECIMAL (35, 2) NULL,
    [closing_balance]   DECIMAL (23, 2) NULL,
    [credit_limit]      VARCHAR (8000)  NULL,
    [main_ta_id]        BIGINT          NULL,
    [create_time]       DATETIME2 (6)   NULL,
    [update_time]       DATETIME2 (6)   NULL,
    [customer_name]     VARCHAR (8000)  NULL,
    [pams_customer_id]  BIGINT          NULL,
    [Sales_Update]      DECIMAL (34, 2) NULL
);


GO