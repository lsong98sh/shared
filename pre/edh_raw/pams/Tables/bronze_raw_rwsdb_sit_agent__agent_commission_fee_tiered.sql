CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_commission_fee_tiered] (
    [ID]                          BIGINT          NULL,
    [fee_id]                      VARCHAR (8000)  NULL,
    [tpl_id]                      VARCHAR (8000)  NULL,
    [tiered_id]                   VARCHAR (8000)  NULL,
    [fee_start_date]              DATETIME2 (6)   NULL,
    [fee_end_date]                DATETIME2 (6)   NULL,
    [commission_fee_amount]       DECIMAL (13, 2) NULL,
    [commission_tax_amount]       DECIMAL (13, 2) NULL,
    [commodity_package_spec_type] VARCHAR (8000)  NULL,
    [commodity_package_spec_id]   VARCHAR (8000)  NULL,
    [commodity_type]              VARCHAR (8000)  NULL,
    [commodity_spec_id]           VARCHAR (8000)  NULL,
    [theme_park_code]             VARCHAR (8000)  NULL,
    [commodity_catalog_id]        VARCHAR (8000)  NULL
);


GO