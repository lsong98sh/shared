CREATE TABLE [Eatec_Eatec].[STAGING_customer] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [CustomerID]            BIGINT         NULL,
    [CustomerName]          VARCHAR (8000) NULL,
    [Status]                VARCHAR (8000) NULL,
    [CreateDate]            VARCHAR (8000) NULL,
    [UpdateTime]            VARCHAR (8000) NULL
);


GO