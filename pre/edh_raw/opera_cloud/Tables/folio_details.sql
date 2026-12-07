CREATE TABLE [opera_cloud].[folio_details] (
    [framework_source_name]     VARCHAR (8000) NULL,
    [framework_created_eid]     BIGINT         NULL,
    [framework_updated_eid]     BIGINT         NULL,
    [framework_updated_at]      DATETIME2 (6)  NULL,
    [folio_type]                VARCHAR (8000) NULL,
    [bill_no]                   BIGINT         NULL,
    [bill_generation_date]      VARCHAR (8000) NULL,
    [bill_generation_date_char] VARCHAR (8000) NULL,
    [fiscal_bill_no]            VARCHAR (8000) NULL,
    [status]                    VARCHAR (8000) NULL,
    [room]                      BIGINT         NULL,
    [display_name]              VARCHAR (8000) NULL,
    [trx_no]                    BIGINT         NULL,
    [trx_code]                  BIGINT         NULL,
    [trx_date]                  VARCHAR (8000) NULL,
    [ft_debit]                  FLOAT (53)     NULL,
    [ft_credit]                 FLOAT (53)     NULL,
    [transaction_description]   VARCHAR (8000) NULL,
    [sumft_debitperbill_no]     FLOAT (53)     NULL,
    [sumft_creditperbill_no]    FLOAT (53)     NULL,
    [sumft_debitperreport]      FLOAT (53)     NULL,
    [sumft_creditperreport]     FLOAT (53)     NULL,
    [cf_logo]                   VARCHAR (8000) NULL
);


GO