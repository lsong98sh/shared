CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_hotel_offer_product_package_code] (
    [id]                                  INT            NULL,
    [hotel_offer_product_profile_id]      VARCHAR (8000) NULL,
    [hotel_offer_product_hotel_id]        VARCHAR (8000) NULL,
    [hotel_offer_product_package_code_id] VARCHAR (8000) NULL,
    [package_code]                        VARCHAR (8000) NULL,
    [hotel_code]                          VARCHAR (8000) NULL,
    [sort_index]                          INT            NULL,
    [created_at]                          DATETIME2 (6)  NULL,
    [updated_at]                          DATETIME2 (6)  NULL,
    [promotion_flag]                      SMALLINT       NULL
);


GO