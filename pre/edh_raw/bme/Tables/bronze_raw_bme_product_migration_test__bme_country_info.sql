CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_country_info] (
    [id]            BIGINT         NULL,
    [ip_from]       BIGINT         NULL,
    [ip_to]         BIGINT         NULL,
    [active_status] SMALLINT       NULL,
    [country_code]  VARCHAR (8000) NULL,
    [country_name]  VARCHAR (8000) NULL,
    [created_at]    DATETIME2 (6)  NULL,
    [updated_at]    DATETIME2 (6)  NULL,
    [country_short] VARCHAR (8000) NULL
);


GO