CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_restaurant_rule_relation] (
    [id]              BIGINT         NULL,
    [rule_id]         BIGINT         NULL,
    [restaurant_code] VARCHAR (8000) NULL,
    [priority]        INT            NULL,
    [create_time]     DATETIME2 (6)  NULL,
    [update_time]     DATETIME2 (6)  NULL
);


GO