CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__execute_case] (
    [id]          BIGINT         NULL,
    [case_id]     BIGINT         NULL,
    [case_name]   VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL,
    [state]       VARCHAR (8000) NULL,
    [owner_case]  BIGINT         NULL
);


GO