CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_advanced_country_info] (
    [id]            BIGINT           NULL,
    [network_start] VARBINARY (8000) NULL,
    [network_end]   VARBINARY (8000) NULL,
    [active_status] SMALLINT         NULL,
    [country_code]  VARCHAR (8000)   NULL,
    [country_name]  VARCHAR (8000)   NULL,
    [created_at]    DATETIME2 (6)    NULL,
    [updated_at]    DATETIME2 (6)    NULL
);


GO