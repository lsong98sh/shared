CREATE TABLE [bme].[bronze_raw_bmereport__report_lead_planning_daily_log_bak] (
    [id]            BIGINT         NULL,
    [lead_id]       VARCHAR (8000) NULL,
    [object_type]   INT            NULL,
    [lead_source]   VARCHAR (8000) NULL,
    [lead_status]   VARCHAR (8000) NULL,
    [pic_user_code] VARCHAR (8000) NULL,
    [pic_user_name] VARCHAR (8000) NULL,
    [created_time]  DATETIME2 (6)  NULL,
    [updated_time]  DATETIME2 (6)  NULL
);


GO