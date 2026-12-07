CREATE TABLE [bme].[bronze_raw_bmereport__report_bd_kpi_data] (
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
    [REGION_COUNTRY] VARCHAR (8000) NULL
);


GO