CREATE TABLE [silver].[silver_fct_agent_buyer_created_tax_invoice_di] (
    [filename]                        VARCHAR (8000)  NULL,
    [invoice_date]                    DATETIME2 (6)   NULL,
    [ta_id]                           BIGINT          NULL,
    [ACCOUNT_BOOK_ID]                 BIGINT          NULL,
    [ACCOUNT_BOOK_TYPE]               VARCHAR (8000)  NULL,
    [TRAN_TYPE]                       VARCHAR (8000)  NULL,
    [GST_AMOUNT]                      DECIMAL (23, 2) NULL,
    [BEF_GST_AMOUNT]                  DECIMAL (23, 2) NULL,
    [charge]                          DECIMAL (23, 2) NULL,
    [CREATE_TIME]                     DATETIME2 (6)   NULL,
    [peoplesoft_ewallet_id]           VARCHAR (8000)  NULL,
    [peoplesoft_ar_account_id]        VARCHAR (8000)  NULL,
    [galaxy_ewallet]                  VARCHAR (8000)  NULL,
    [galaxy_ar_credit]                VARCHAR (8000)  NULL,
    [company_name]                    VARCHAR (8000)  NULL,
    [gst_reg_no]                      VARCHAR (8000)  NULL,
    [tax_invoice_or_credit_note_no]   VARCHAR (8000)  NULL,
    [tax_invoice_or_credit_note_date] DATETIME2 (6)   NULL,
    [snapp_ewallet]                   VARCHAR (8000)  NULL,
    [snapp_ar_credit]                 VARCHAR (8000)  NULL,
    [product_chanel]                  VARCHAR (8000)  NULL
);


GO