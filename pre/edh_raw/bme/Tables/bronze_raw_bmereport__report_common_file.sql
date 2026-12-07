CREATE TABLE [bme].[bronze_raw_bmereport__report_common_file] (
    [id]          BIGINT         NULL,
    [union_code]  VARCHAR (8000) NULL,
    [type]        VARCHAR (8000) NULL,
    [center]      VARCHAR (8000) NULL,
    [file_info]   VARCHAR (8000) NULL,
    [file_status] VARCHAR (8000) NULL,
    [update_time] DATETIME2 (6)  NULL,
    [create_time] DATETIME2 (6)  NULL
);


GO