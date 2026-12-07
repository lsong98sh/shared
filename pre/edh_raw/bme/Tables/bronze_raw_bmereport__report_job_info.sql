CREATE TABLE [bme].[bronze_raw_bmereport__report_job_info] (
    [id]               INT            NULL,
    [job_code]         VARCHAR (8000) NULL,
    [xxl_job_id]       INT            NULL,
    [job_name]         VARCHAR (8000) NULL,
    [job_cron]         VARCHAR (8000) NULL,
    [job_desc]         VARCHAR (8000) NULL,
    [executor_handler] VARCHAR (8000) NULL,
    [executor_sql]     VARCHAR (8000) NULL,
    [last_send_time]   DATETIME2 (6)  NULL,
    [job_status]       VARCHAR (8000) NULL,
    [is_delete]        SMALLINT       NULL,
    [receiver]         VARCHAR (8000) NULL,
    [create_time]      DATETIME2 (6)  NULL,
    [update_time]      DATETIME2 (6)  NULL,
    [author]           VARCHAR (8000) NULL
);


GO