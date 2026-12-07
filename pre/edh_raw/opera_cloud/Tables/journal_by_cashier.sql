CREATE TABLE [opera_cloud].[journal_by_cashier] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [list_g_is_internal_yn] VARCHAR (8000) NULL,
    [r_debit]               BIGINT         NULL,
    [r_credit]              BIGINT         NULL,
    [logo]                  VARCHAR (8000) NULL
);


GO