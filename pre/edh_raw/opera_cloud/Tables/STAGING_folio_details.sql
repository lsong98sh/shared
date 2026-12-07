CREATE TABLE [opera_cloud].[STAGING_folio_details] (
    [framework_source_name]                                                                 VARCHAR (8000) NULL,
    [framework_created_eid]                                                                 BIGINT         NULL,
    [framework_updated_eid]                                                                 BIGINT         NULL,
    [framework_updated_at]                                                                  DATETIME2 (6)  NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.FOLIO_TYPE]                                     VARCHAR (8000) NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.BILL_NO]                                        BIGINT         NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.BILL_GENERATION_DATE]                           VARCHAR (8000) NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.BILL_GENERATION_DATE_CHAR]                      VARCHAR (8000) NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.FISCAL_BILL_NO]                                 VARCHAR (8000) NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.STATUS]                                         VARCHAR (8000) NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.ROOM]                                           BIGINT         NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.DISPLAY_NAME]                                   VARCHAR (8000) NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.LIST_G_TRX_NO.G_TRX_NO.TRX_NO]                  BIGINT         NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.LIST_G_TRX_NO.G_TRX_NO.TRX_CODE]                BIGINT         NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.LIST_G_TRX_NO.G_TRX_NO.TRX_DATE]                VARCHAR (8000) NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.LIST_G_TRX_NO.G_TRX_NO.FT_DEBIT]                FLOAT (53)     NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.LIST_G_TRX_NO.G_TRX_NO.FT_CREDIT]               FLOAT (53)     NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.LIST_G_TRX_NO.G_TRX_NO.TRANSACTION_DESCRIPTION] VARCHAR (8000) NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.SUMFT_DEBITPERBILL_NO]                          FLOAT (53)     NULL,
    [FOLIO_DETAILS.LIST_G_BILL_NO.G_BILL_NO.SUMFT_CREDITPERBILL_NO]                         FLOAT (53)     NULL,
    [FOLIO_DETAILS.SUMFT_DEBITPERREPORT]                                                    FLOAT (53)     NULL,
    [FOLIO_DETAILS.SUMFT_CREDITPERREPORT]                                                   FLOAT (53)     NULL,
    [FOLIO_DETAILS.CF_LOGO]                                                                 VARCHAR (8000) NULL
);


GO