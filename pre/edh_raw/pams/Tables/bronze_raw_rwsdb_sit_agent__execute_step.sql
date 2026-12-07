CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__execute_step] (
    [id]          BIGINT         NULL,
    [case_id]     BIGINT         NULL,
    [method]      VARCHAR (8000) NULL,
    [obj]         VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL,
    [obj_value]   VARCHAR (8000) NULL,
    [case_order]  BIGINT         NULL,
    [state]       VARCHAR (8000) NULL,
    [description] VARCHAR (8000) NULL,
    [owner_case]  BIGINT         NULL
);


GO