CREATE TABLE [bme].[bronze_raw_bmereport__report_sales_kpi_data_his] (
    [ID]             INT            NULL,
    [MONTH]          INT            NULL,
    [RM_CODE]        VARCHAR (8000) NULL,
    [RM_REGION]      VARCHAR (8000) NULL,
    [KPI]            BIGINT         NULL,
    [GAMING_TYPE]    VARCHAR (8000) NULL,
    [CREATED_BY]     VARCHAR (8000) NULL,
    [CREATED_TIME]   DATETIME2 (6)  NULL,
    [UPDATED_BY]     VARCHAR (8000) NULL,
    [UPDATED_TIME]   DATETIME2 (6)  NULL,
    [HISTORY_TIME]   DATETIME2 (6)  NULL,
    [RELATION_ID]    INT            NULL,
    [REGION_COUNTRY] VARCHAR (8000) NULL
);


GO