CREATE TABLE [opera_cloud].[STAGING_journal_by_cashier] (
    [framework_source_name]                VARCHAR (8000) NULL,
    [framework_created_eid]                BIGINT         NULL,
    [framework_updated_eid]                BIGINT         NULL,
    [framework_updated_at]                 DATETIME2 (6)  NULL,
    [FINJRNLBYTRANS.LIST_G_IS_INTERNAL_YN] VARCHAR (8000) NULL,
    [FINJRNLBYTRANS.R_DEBIT]               BIGINT         NULL,
    [FINJRNLBYTRANS.R_CREDIT]              BIGINT         NULL,
    [FINJRNLBYTRANS.LOGO]                  VARCHAR (8000) NULL
);


GO