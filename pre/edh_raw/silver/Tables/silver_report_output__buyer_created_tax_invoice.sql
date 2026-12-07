CREATE TABLE [silver].[silver_report_output__buyer_created_tax_invoice] (
    [type]                            VARCHAR (8000) NULL,
    [customer_name]                   VARCHAR (8000) NULL,
    [pams_customer_id]                BIGINT         NULL,
    [people_soft_customer_id]         VARCHAR (8000) NULL,
    [galaxy_customer_id]              VARCHAR (8000) NULL,
    [bci_tax_invoice_date]            VARCHAR (8000) NULL,
    [bci_tax_invoice_month]           VARCHAR (8000) NULL,
    [bci_tax_invoice_number]          VARCHAR (8000) NULL,
    [pcc_date]                        VARCHAR (8000) NULL,
    [pcc_number]                      VARCHAR (8000) NULL,
    [gst_indicator]                   VARCHAR (8000) NULL,
    [gst_code]                        VARCHAR (8000) NULL,
    [total_amount_exc_gst]            FLOAT (53)     NULL,
    [total_gst_amount]                FLOAT (53)     NULL,
    [total_amount_inc_amount]         FLOAT (53)     NULL,
    [main_ta_id]                      BIGINT         NULL,
    [create_time]                     DATETIME2 (6)  NULL,
    [update_time]                     DATETIME2 (6)  NULL,
    [tax_invoice_or_credit_note_no]   VARCHAR (8000) NULL,
    [tax_invoice_or_credit_note_date] VARCHAR (8000) NULL,
    [relation_no]                     VARCHAR (8000) NULL,
    [gst_rate]                        VARCHAR (8000) NULL
);


GO