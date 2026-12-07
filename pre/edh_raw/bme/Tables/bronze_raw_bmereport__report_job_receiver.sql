CREATE TABLE [bme].[bronze_raw_bmereport__report_job_receiver] (
    [id]          INT            NULL,
    [job_id]      INT            NULL,
    [user_code]   VARCHAR (8000) NULL,
    [user_type]   VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL
);


GO