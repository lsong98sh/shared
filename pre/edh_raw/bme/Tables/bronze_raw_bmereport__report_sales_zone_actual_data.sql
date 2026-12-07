CREATE TABLE [bme].[bronze_raw_bmereport__report_sales_zone_actual_data] (
    [ID]                INT            NULL,
    [GAMING_TYPE]       VARCHAR (8000) NULL,
    [ZONE]              VARCHAR (8000) NULL,
    [MONTH]             INT            NULL,
    [SALES_PERFORMANCE] BIGINT         NULL,
    [CREATED_BY]        VARCHAR (8000) NULL,
    [CREATED_TIME]      DATETIME2 (6)  NULL,
    [UPDATED_BY]        VARCHAR (8000) NULL,
    [UPDATED_TIME]      DATETIME2 (6)  NULL
);


GO