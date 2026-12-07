CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_buyer_created_tax_invoice] (
    [id]                    BIGINT          NULL,
    [filename]              VARCHAR (8000)  NULL,
    [invoice_date]          DATETIME2 (6)   NULL,
    [ta_id]                 BIGINT          NULL,
    [ta_name]               VARCHAR (8000)  NULL,
    [account_id]            BIGINT          NULL,
    [account_book_id]       BIGINT          NULL,
    [creator_id]            BIGINT          NULL,
    [creator_name]          VARCHAR (8000)  NULL,
    [created_time]          DATETIME2 (6)   NULL,
    [updater_id]            BIGINT          NULL,
    [updater_name]          VARCHAR (8000)  NULL,
    [updated_time]          DATETIME2 (6)   NULL,
    [transaction_date_from] DATETIME2 (6)   NULL,
    [transaction_date_to]   DATETIME2 (6)   NULL,
    [status]                VARCHAR (8000)  NULL,
    [type]                  VARCHAR (8000)  NULL,
    [relation_no]           VARCHAR (8000)  NULL,
    [agent_code]            VARCHAR (8000)  NULL,
    [invoice_fee_amount]    DECIMAL (23, 2) NULL,
    [gst_rate]              VARCHAR (8000)  NULL
);


GO