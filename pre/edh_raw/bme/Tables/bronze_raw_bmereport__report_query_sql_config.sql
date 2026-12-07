CREATE TABLE [bme].[bronze_raw_bmereport__report_query_sql_config] (
    [ID]          BIGINT         NULL,
    [report_id]   BIGINT         NULL,
    [sql_content] VARCHAR (8000) NULL,
    [sql_type]    VARCHAR (8000) NULL,
    [is_simple]   SMALLINT       NULL,
    [create_time] DATETIME2 (6)  NULL,
    [status]      VARCHAR (8000) NULL,
    [sort]        INT            NULL
);


GO