CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_commission_commodity_binding] (
    [ID]                    BIGINT         NULL,
    [binding_id]            VARCHAR (8000) NULL,
    [tpl_id]                VARCHAR (8000) NULL,
    [commodity_type]        VARCHAR (8000) NULL,
    [commodity_spec_id]     VARCHAR (8000) NULL,
    [commodity_order]       INT            NULL,
    [status]                VARCHAR (8000) NULL,
    [status_time]           DATETIME2 (6)  NULL,
    [create_staff]          VARCHAR (8000) NULL,
    [create_time]           DATETIME2 (6)  NULL,
    [theme_park_code]       VARCHAR (8000) NULL,
    [commodity_description] VARCHAR (8000) NULL,
    [commodity_catalog_id]  VARCHAR (8000) NULL,
    [usage_scope]           VARCHAR (8000) NULL
);


GO