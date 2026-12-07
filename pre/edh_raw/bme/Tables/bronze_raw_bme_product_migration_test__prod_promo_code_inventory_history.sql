CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_promo_code_inventory_history] (
    [id]           BIGINT         NULL,
    [created_time] DATETIME2 (6)  NULL,
    [update_time]  DATETIME2 (6)  NULL,
    [promo_code]   VARCHAR (8000) NULL,
    [count]        INT            NULL,
    [reference]    VARCHAR (8000) NULL,
    [status]       SMALLINT       NULL
);


GO