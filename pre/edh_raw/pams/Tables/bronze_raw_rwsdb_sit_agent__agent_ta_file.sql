CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_ta_file] (
    [ID]          BIGINT         NULL,
    [ta_id]       BIGINT         NULL,
    [file_field]  VARCHAR (8000) NULL,
    [file_name]   VARCHAR (8000) NULL,
    [file_path]   VARCHAR (8000) NULL,
    [source_name] VARCHAR (8000) NULL,
    [status]      VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL,
    [create_by]   VARCHAR (8000) NULL,
    [update_by]   VARCHAR (8000) NULL
);


GO