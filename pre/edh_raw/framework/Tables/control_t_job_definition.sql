CREATE TABLE [framework].[control_t_job_definition] (
    [job_code]       VARCHAR (8000) NULL,
    [job_type]       VARCHAR (8000) NULL,
    [timeout_minute] INT            NULL,
    [is_active]      BIT            NULL,
    [notes]          VARCHAR (8000) NULL
);


GO