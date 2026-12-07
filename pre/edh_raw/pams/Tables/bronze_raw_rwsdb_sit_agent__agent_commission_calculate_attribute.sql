CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_commission_calculate_attribute] (
    [ID]          BIGINT         NULL,
    [attr_id]     VARCHAR (8000) NULL,
    [agent_id]    VARCHAR (8000) NULL,
    [attr_name]   VARCHAR (8000) NULL,
    [attr_value]  VARCHAR (8000) NULL,
    [status]      VARCHAR (8000) NULL,
    [status_time] DATETIME2 (6)  NULL,
    [create_time] DATETIME2 (6)  NULL
);


GO