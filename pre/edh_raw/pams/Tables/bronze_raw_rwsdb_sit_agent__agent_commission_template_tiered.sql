CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_commission_template_tiered] (
    [ID]               BIGINT          NULL,
    [tpl_id]           VARCHAR (8000)  NULL,
    [tiered_id]        VARCHAR (8000)  NULL,
    [tier_order]       INT             NULL,
    [minimum]          BIGINT          NULL,
    [maxmum]           BIGINT          NULL,
    [commission_value] DECIMAL (15, 4) NULL,
    [status]           VARCHAR (8000)  NULL,
    [status_time]      DATETIME2 (6)   NULL,
    [create_staff]     VARCHAR (8000)  NULL,
    [create_time]      DATETIME2 (6)   NULL
);


GO