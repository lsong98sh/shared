CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__tax_configuration] (
    [id]          INT            NULL,
    [tax_id]      VARCHAR (8000) NULL,
    [tax_code]    VARCHAR (8000) NULL,
    [date_from]   DATETIME2 (6)  NULL,
    [date_to]     DATETIME2 (6)  NULL,
    [tax_value]   DECIMAL (10)   NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL,
    [tax_name]    VARCHAR (8000) NULL,
    [origin_id]   VARCHAR (8000) NULL
);


GO