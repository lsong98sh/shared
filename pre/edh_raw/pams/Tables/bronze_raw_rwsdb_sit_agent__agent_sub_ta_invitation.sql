CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_sub_ta_invitation] (
    [ID]          BIGINT         NULL,
    [ta_id]       BIGINT         NULL,
    [email]       VARCHAR (8000) NULL,
    [content]     VARCHAR (8000) NULL,
    [status]      VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL
);


GO