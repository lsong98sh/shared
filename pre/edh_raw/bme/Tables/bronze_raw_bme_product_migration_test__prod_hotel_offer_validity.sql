CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_hotel_offer_validity] (
    [id]                  BIGINT         NULL,
    [offer_no]            VARCHAR (8000) NULL,
    [visiting_start_date] DATETIME2 (6)  NULL,
    [visiting_end_date]   DATETIME2 (6)  NULL,
    [sales_start_date]    DATETIME2 (6)  NULL,
    [sales_end_date]      DATETIME2 (6)  NULL,
    [created_at]          DATETIME2 (6)  NULL,
    [updated_at]          DATETIME2 (6)  NULL
);


GO