CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_dynamic_price_rule_config] (
    [rule_id]             BIGINT         NULL,
    [description]         VARCHAR (8000) NULL,
    [rule_dsl]            VARCHAR (8000) NULL,
    [created_by]          VARCHAR (8000) NULL,
    [activation_start_at] DATETIME2 (6)  NULL,
    [activation_end_at]   DATETIME2 (6)  NULL,
    [created_at]          DATETIME2 (6)  NULL,
    [updated_at]          DATETIME2 (6)  NULL
);


GO