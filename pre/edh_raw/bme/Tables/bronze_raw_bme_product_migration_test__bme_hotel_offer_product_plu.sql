CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_hotel_offer_product_plu] (
    [id]                             INT            NULL,
    [hotel_offer_product_profile_id] VARCHAR (8000) NULL,
    [hotel_offer_product_plu_id]     VARCHAR (8000) NULL,
    [product_no]                     VARCHAR (8000) NULL,
    [plu_code]                       VARCHAR (8000) NULL,
    [plu_type]                       VARCHAR (8000) NULL,
    [voucher_quantity_type]          VARCHAR (8000) NULL,
    [quantity]                       INT            NULL,
    [sort_index]                     INT            NULL,
    [created_at]                     DATETIME2 (6)  NULL,
    [updated_at]                     DATETIME2 (6)  NULL,
    [promotion_flag]                 SMALLINT       NULL
);


GO