CREATE TABLE [bme].[bronze_raw_bmereport__report_sales_statistics_activity_summary_backup20210602] (
    [id]            BIGINT         NULL,
    [region_code]   VARCHAR (8000) NULL,
    [month]         INT            NULL,
    [activity_code] VARCHAR (8000) NULL,
    [activity_name] VARCHAR (8000) NULL,
    [pw_band]       VARCHAR (8000) NULL,
    [member_count]  INT            NULL,
    [create_time]   DATETIME2 (6)  NULL,
    [update_time]   DATETIME2 (6)  NULL
);


GO