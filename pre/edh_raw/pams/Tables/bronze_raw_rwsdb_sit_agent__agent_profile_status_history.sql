CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_profile_status_history] (
    [ID]            BIGINT         NULL,
    [month]         INT            NULL,
    [relation_id]   BIGINT         NULL,
    [relation_type] VARCHAR (8000) NULL,
    [status_before] VARCHAR (8000) NULL,
    [status_after]  VARCHAR (8000) NULL,
    [updated_by]    VARCHAR (8000) NULL,
    [created_by]    VARCHAR (8000) NULL,
    [created_time]  DATETIME2 (6)  NULL,
    [updated_time]  DATETIME2 (6)  NULL,
    [create_ta_id]  BIGINT         NULL
);


GO