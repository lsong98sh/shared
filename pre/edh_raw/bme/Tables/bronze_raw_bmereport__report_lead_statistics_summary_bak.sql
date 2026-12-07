CREATE TABLE [bme].[bronze_raw_bmereport__report_lead_statistics_summary_bak] (
    [id]                     BIGINT          NULL,
    [month]                  INT             NULL,
    [kpi]                    DECIMAL (20, 2) NULL,
    [actual_win]             DECIMAL (18, 4) NULL,
    [lead_forecast]          DECIMAL (18, 4) NULL,
    [region_code]            VARCHAR (8000)  NULL,
    [contacted_member_total] INT             NULL,
    [number_of_visitors]     INT             NULL,
    [created_time]           DATETIME2 (6)   NULL,
    [updated_time]           DATETIME2 (6)   NULL
);


GO