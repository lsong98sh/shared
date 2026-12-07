CREATE TABLE [bme].[bronze_raw_bmereport__report_schedule_log] (
    [id]               INT            NULL,
    [job_code]         VARCHAR (8000) NULL,
    [task_name]        VARCHAR (8000) NULL,
    [report_type]      VARCHAR (8000) NULL,
    [parent_task_id]   VARCHAR (8000) NULL,
    [report_frequency] VARCHAR (8000) NULL,
    [execute_time]     DATETIME2 (6)  NULL,
    [status]           VARCHAR (8000) NULL,
    [create_by]        VARCHAR (8000) NULL,
    [report_file_name] VARCHAR (8000) NULL,
    [file_folder]      VARCHAR (8000) NULL,
    [create_time]      DATETIME2 (6)  NULL,
    [update_by]        VARCHAR (8000) NULL,
    [update_time]      DATETIME2 (6)  NULL,
    [remarks]          VARCHAR (8000) NULL,
    [month]            INT            NULL,
    [expect_time]      DATETIME2 (6)  NULL,
    [executor_sql]     VARCHAR (8000) NULL,
    [schedule_desc]    VARCHAR (8000) NULL,
    [source]           VARCHAR (8000) NULL,
    [created_by_role]  VARCHAR (8000) NULL,
    [ta_id]            VARCHAR (8000) NULL
);


GO