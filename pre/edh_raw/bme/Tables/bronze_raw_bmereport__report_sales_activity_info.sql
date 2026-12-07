CREATE TABLE [bme].[bronze_raw_bmereport__report_sales_activity_info] (
    [id]                  BIGINT         NULL,
    [activity_code]       VARCHAR (8000) NULL,
    [activity_name]       VARCHAR (8000) NULL,
    [activity_type]       VARCHAR (8000) NULL,
    [activity_start_time] DATETIME2 (6)  NULL,
    [activity_end_time]   DATETIME2 (6)  NULL,
    [status]              INT            NULL,
    [create_time]         DATETIME2 (6)  NULL,
    [update_time]         DATETIME2 (6)  NULL,
    [remark]              VARCHAR (8000) NULL
);


GO