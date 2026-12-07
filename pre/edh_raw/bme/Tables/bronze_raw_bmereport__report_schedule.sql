CREATE TABLE [bme].[bronze_raw_bmereport__report_schedule] (
    [id]                  INT            NULL,
    [job_code]            VARCHAR (8000) NULL,
    [xxl_job_id]          INT            NULL,
    [report_name]         VARCHAR (8000) NULL,
    [report_type]         VARCHAR (8000) NULL,
    [cron_type]           VARCHAR (8000) NULL,
    [execute_once_time]   DATETIME2 (6)  NULL,
    [cron_expression]     VARCHAR (8000) NULL,
    [executor_handler]    VARCHAR (8000) NULL,
    [executor_sql]        VARCHAR (8000) NULL,
    [last_execute_time]   DATETIME2 (6)  NULL,
    [job_status]          VARCHAR (8000) NULL,
    [is_delete]           SMALLINT       NULL,
    [create_by]           VARCHAR (8000) NULL,
    [create_time]         DATETIME2 (6)  NULL,
    [update_by]           VARCHAR (8000) NULL,
    [update_time]         DATETIME2 (6)  NULL,
    [schedule_desc]       VARCHAR (8000) NULL,
    [monthly_execute_day] VARCHAR (8000) NULL,
    [source]              VARCHAR (8000) NULL,
    [created_by_role]     VARCHAR (8000) NULL,
    [ta_id]               VARCHAR (8000) NULL
);


GO