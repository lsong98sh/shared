CREATE TABLE [bme].[bronze_raw_bmereport__report_sales_kpi_data] (
    [id]            BIGINT          NULL,
    [month]         INT             NULL,
    [sales_code]    VARCHAR (8000)  NULL,
    [business_unit] VARCHAR (8000)  NULL,
    [kpi]           DECIMAL (20, 2) NULL,
    [created_by]    VARCHAR (8000)  NULL,
    [created_time]  DATETIME2 (6)   NULL,
    [updated_by]    VARCHAR (8000)  NULL,
    [updated_time]  DATETIME2 (6)   NULL
);


GO