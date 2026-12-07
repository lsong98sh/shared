CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_hotel_tax_configuration] (
    [id]             BIGINT        NULL,
    [start_date]     DATETIME2 (6) NULL,
    [end_date]       DATETIME2 (6) NULL,
    [gst_rate]       DECIMAL (10)  NULL,
    [service_charge] DECIMAL (10)  NULL,
    [created_at]     DATETIME2 (6) NULL,
    [updated_at]     DATETIME2 (6) NULL
);


GO