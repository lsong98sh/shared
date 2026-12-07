CREATE TABLE [bme].[bronze_raw_bmereport__report_sales_statistics_performance_backup20210609] (
    [id]                        BIGINT          NULL,
    [region_code]               VARCHAR (8000)  NULL,
    [month]                     INT             NULL,
    [user_code]                 VARCHAR (8000)  NULL,
    [user_name]                 VARCHAR (8000)  NULL,
    [actual_win]                DECIMAL (18, 4) NULL,
    [sales_forecast]            DECIMAL (18, 4) NULL,
    [forecast_visits]           BIGINT          NULL,
    [sales_forecast_visits]     BIGINT          NULL,
    [actual_visits]             BIGINT          NULL,
    [number_of_visitors]        INT             NULL,
    [system_forecast]           DECIMAL (18, 4) NULL,
    [member_total]              INT             NULL,
    [contacted_member_total]    INT             NULL,
    [un_contacted_member_total] INT             NULL,
    [contacted_content]         VARCHAR (8000)  NULL,
    [pw_sum]                    DECIMAL (18, 4) NULL,
    [actual_win_ytd]            DECIMAL (18, 4) NULL,
    [actual_visits_ytd]         BIGINT          NULL,
    [create_time]               DATETIME2 (6)   NULL,
    [update_time]               DATETIME2 (6)   NULL
);


GO