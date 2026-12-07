CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_hotel_offer_sub_product_price_definition] (
    [id]                               INT            NULL,
    [main_product_price_definition_id] INT            NULL,
    [price_rule_id]                    INT            NULL,
    [reference_no]                     VARCHAR (8000) NULL,
    [discount_type]                    VARCHAR (8000) NULL,
    [discount_value]                   VARCHAR (8000) NULL,
    [created_at]                       DATETIME2 (6)  NULL,
    [updated_at]                       DATETIME2 (6)  NULL
);


GO