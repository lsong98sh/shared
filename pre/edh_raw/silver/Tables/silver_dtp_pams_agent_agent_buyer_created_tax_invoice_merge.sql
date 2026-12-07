CREATE TABLE [silver].[silver_dtp_pams_agent_agent_buyer_created_tax_invoice_merge] (
    [id]                               BIGINT         NULL,
    [filename]                         VARCHAR (8000) NULL,
    [invoice_date]                     VARCHAR (8000) NULL,
    [ta_id]                            BIGINT         NULL,
    [ta_name]                          VARCHAR (8000) NULL,
    [account_id]                       BIGINT         NULL,
    [account_book_id]                  BIGINT         NULL,
    [transaction_date_from]            DATETIME2 (6)  NULL,
    [transaction_date_to]              DATETIME2 (6)  NULL,
    [status]                           VARCHAR (8000) NULL,
    [type]                             VARCHAR (8000) NULL,
    [relation_no]                      VARCHAR (8000) NULL,
    [created_time]                     DATETIME2 (6)  NULL,
    [reation_no_transaction_date_from] DATETIME2 (6)  NULL,
    [reation_no_transaction_date_to]   DATETIME2 (6)  NULL,
    [raw_invoice_date]                 DATETIME2 (6)  NULL,
    [gst_rate]                         VARCHAR (8000) NULL
);


GO