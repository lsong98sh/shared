CREATE TABLE [bme].[bronze_raw_bmereport__report_buyer_created_tax_invoice] (
    [id]                              BIGINT          NULL,
    [type]                            VARCHAR (8000)  NULL,
    [customer_name]                   VARCHAR (8000)  NULL,
    [pams_customer_id]                VARCHAR (8000)  NULL,
    [people_soft_customer_id]         VARCHAR (8000)  NULL,
    [galaxy_customer_id]              VARCHAR (8000)  NULL,
    [bci_tax_invoice_date]            DATETIME2 (6)   NULL,
    [bci_tax_invoice_month]           INT             NULL,
    [bci_tax_invoice_number]          VARCHAR (8000)  NULL,
    [pcc_date]                        DATETIME2 (6)   NULL,
    [pcc_number]                      VARCHAR (8000)  NULL,
    [gst_indicator]                   VARCHAR (8000)  NULL,
    [gst_code]                        VARCHAR (8000)  NULL,
    [total_amount_exc_gst]            DECIMAL (20, 2) NULL,
    [total_gst_amount]                DECIMAL (20, 2) NULL,
    [total_amount_inc_amount]         DECIMAL (20, 2) NULL,
    [main_ta_id]                      BIGINT          NULL,
    [create_time]                     DATETIME2 (6)   NULL,
    [update_time]                     DATETIME2 (6)   NULL,
    [tax_invoice_or_credit_note_no]   VARCHAR (8000)  NULL,
    [tax_invoice_or_credit_note_date] DATETIME2 (6)   NULL,
    [relation_no]                     VARCHAR (8000)  NULL,
    [gst_rate]                        VARCHAR (8000)  NULL
);


GO