CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_commission_commodity_catalog] (
    [ID]                         BIGINT         NULL,
    [commodity_type]             VARCHAR (8000) NULL,
    [commodity_spec_id]          VARCHAR (8000) NULL,
    [parent_commodity_spec_type] VARCHAR (8000) NULL,
    [parent_commodity_spec_id]   VARCHAR (8000) NULL,
    [create_time]                DATETIME2 (6)  NULL,
    [theme_park_code]            VARCHAR (8000) NULL,
    [commodity_description]      VARCHAR (8000) NULL,
    [commodity_catalog_id]       VARCHAR (8000) NULL,
    [commodity_path]             VARCHAR (8000) NULL,
    [root_commodity_spec_type]   VARCHAR (8000) NULL,
    [root_commodity_spec_id]     VARCHAR (8000) NULL
);


GO