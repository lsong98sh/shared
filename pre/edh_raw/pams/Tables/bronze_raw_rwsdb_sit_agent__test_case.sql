CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__test_case] (
    [case_id]     BIGINT         NULL,
    [case_name]   VARCHAR (8000) NULL,
    [is_run]      INT            NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL,
    [page_name]   VARCHAR (8000) NULL,
    [state]       VARCHAR (8000) NULL,
    [description] VARCHAR (8000) NULL,
    [case_list]   VARCHAR (8000) NULL
);


GO