CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_hotel_restriction] (
    [id]                      BIGINT         NULL,
    [restriction_type]        VARCHAR (8000) NULL,
    [restriction_num_of_days] INT            NULL,
    [hotel_code]              VARCHAR (8000) NULL,
    [room_type]               VARCHAR (8000) NULL,
    [rate_code]               VARCHAR (8000) NULL,
    [current_date]            DATETIME2 (6)  NULL,
    [created_at]              DATETIME2 (6)  NULL,
    [updated_at]              DATETIME2 (6)  NULL
);


GO