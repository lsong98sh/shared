CREATE TABLE [bme].[bronze_raw_bmereport__report_sales_statistics_pw_summary_backup20210602] (
    [id]                  BIGINT          NULL,
    [region_code]         VARCHAR (8000)  NULL,
    [month]               INT             NULL,
    [pw_range]            VARCHAR (8000)  NULL,
    [pw_range_text]       VARCHAR (8000)  NULL,
    [actual_member_total] INT             NULL,
    [actual_visits]       BIGINT          NULL,
    [forecast_visits]     BIGINT          NULL,
    [actual_win]          DECIMAL (18, 4) NULL,
    [forecast_win]        DECIMAL (18, 4) NULL,
    [update_time]         DATETIME2 (6)   NULL,
    [create_time]         DATETIME2 (6)   NULL
);


GO