CREATE TABLE [bme].[bronze_raw_bmereport__report_schedule_config] (
    [id]                INT            NULL,
    [job_code]          VARCHAR (8000) NULL,
    [column_name]       VARCHAR (8000) NULL,
    [display_name]      VARCHAR (8000) NULL,
    [is_display]        VARCHAR (8000) NULL,
    [is_where]          VARCHAR (8000) NULL,
    [is_required_where] VARCHAR (8000) NULL,
    [where_value]       VARCHAR (8000) NULL,
    [display_sort]      INT            NULL,
    [where_sort]        INT            NULL,
    [create_time]       DATETIME2 (6)  NULL,
    [update_time]       DATETIME2 (6)  NULL
);


GO