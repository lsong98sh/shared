CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_promo_code_discount_config] (
    [id]                             BIGINT          NULL,
    [promo_code_info_id]             BIGINT          NULL,
    [minimum_spend]                  DECIMAL (10, 2) NULL,
    [attraction_minimum_quantity]    INT             NULL,
    [apply_when_discount_is_greater] SMALLINT        NULL,
    [issuing_bank_id]                VARCHAR (8000)  NULL,
    [maximum_capped_value]           DECIMAL (8, 2)  NULL,
    [payment_method]                 VARCHAR (8000)  NULL
);


GO