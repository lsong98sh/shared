CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_buyer_created_tax_invoice_prod_test] (
    [id]                    INT            NULL,
    [filename]              VARCHAR (8000) NULL,
    [invoice_date]          VARCHAR (8000) NULL,
    [ta_id]                 INT            NULL,
    [ta_name]               VARCHAR (8000) NULL,
    [account_id]            INT            NULL,
    [account_book_id]       INT            NULL,
    [creator_id]            VARCHAR (8000) NULL,
    [creator_name]          VARCHAR (8000) NULL,
    [created_time]          VARCHAR (8000) NULL,
    [updater_id]            VARCHAR (8000) NULL,
    [updater_name]          VARCHAR (8000) NULL,
    [updated_time]          VARCHAR (8000) NULL,
    [transaction_date_from] VARCHAR (8000) NULL,
    [transaction_date_to]   VARCHAR (8000) NULL,
    [invoice_fee_amount]    FLOAT (53)     NULL,
    [status]                VARCHAR (8000) NULL,
    [type]                  VARCHAR (8000) NULL,
    [relation_no]           VARCHAR (8000) NULL,
    [agent_code]            VARCHAR (8000) NULL,
    [gst_rate]              INT            NULL
);


GO