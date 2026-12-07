CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_ta_profile] (
    [ID]            BIGINT         NULL,
    [status]        VARCHAR (8000) NULL,
    [create_time]   DATETIME2 (6)  NULL,
    [update_time]   DATETIME2 (6)  NULL,
    [update_by]     VARCHAR (8000) NULL,
    [activity_id]   BIGINT         NULL,
    [allow_restart] VARCHAR (8000) NULL
);


GO