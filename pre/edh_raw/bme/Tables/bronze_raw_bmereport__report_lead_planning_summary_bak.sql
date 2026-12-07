CREATE TABLE [bme].[bronze_raw_bmereport__report_lead_planning_summary_bak] (
    [id]            BIGINT         NULL,
    [month]         INT            NULL,
    [object_type]   INT            NULL,
    [lead_source]   VARCHAR (8000) NULL,
    [lead_status]   VARCHAR (8000) NULL,
    [leads_total]   INT            NULL,
    [pic_user_code] VARCHAR (8000) NULL,
    [pic_user_name] VARCHAR (8000) NULL,
    [created_time]  DATETIME2 (6)  NULL,
    [updated_time]  DATETIME2 (6)  NULL
);


GO