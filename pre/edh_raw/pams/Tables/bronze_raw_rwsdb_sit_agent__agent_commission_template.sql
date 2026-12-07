CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_commission_template] (
    [ID]                BIGINT          NULL,
    [tpl_id]            VARCHAR (8000)  NULL,
    [commission_name]   VARCHAR (8000)  NULL,
    [commission_type]   VARCHAR (8000)  NULL,
    [commission_scheme] VARCHAR (8000)  NULL,
    [commission_value]  DECIMAL (15, 4) NULL,
    [usage_scope]       VARCHAR (8000)  NULL,
    [status]            VARCHAR (8000)  NULL,
    [status_time]       DATETIME2 (6)   NULL,
    [create_staff]      VARCHAR (8000)  NULL,
    [create_time]       DATETIME2 (6)   NULL,
    [effective_date]    DATETIME2 (6)   NULL,
    [expiry_date]       DATETIME2 (6)   NULL,
    [caluculate_cycle]  VARCHAR (8000)  NULL,
    [use_status]        VARCHAR (8000)  NULL,
    [modify_staff]      VARCHAR (8000)  NULL,
    [tpl_version]       VARCHAR (8000)  NULL
);


GO