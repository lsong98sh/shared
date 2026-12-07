CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_hotel_offer_product_profile] (
    [id]                             INT            NULL,
    [hotel_offer_product_profile_id] VARCHAR (8000) NULL,
    [offer_no]                       VARCHAR (8000) NULL,
    [product_type]                   VARCHAR (8000) NULL,
    [customer_choice]                VARCHAR (8000) NULL,
    [advance_booking]                INT            NULL,
    [min_number_of_nights]           INT            NULL,
    [max_number_of_nights]           INT            NULL,
    [created_at]                     DATETIME2 (6)  NULL,
    [updated_at]                     DATETIME2 (6)  NULL
);


GO