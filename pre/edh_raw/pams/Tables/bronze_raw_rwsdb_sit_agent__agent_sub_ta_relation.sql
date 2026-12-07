CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_sub_ta_relation] (
    [ID]          BIGINT         NULL,
    [ta_id]       BIGINT         NULL,
    [sub_ta_id]   BIGINT         NULL,
    [status]      VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL,
    [enable]      VARCHAR (8000) NULL
);


GO