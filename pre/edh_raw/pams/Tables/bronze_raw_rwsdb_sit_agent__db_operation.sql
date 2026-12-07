CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__db_operation] (
    [id]          BIGINT         NULL,
    [case_id]     BIGINT         NULL,
    [case_name]   VARCHAR (8000) NULL,
    [prefunc]     VARCHAR (8000) NULL,
    [postfunc]    VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL,
    [description] VARCHAR (8000) NULL
);


GO