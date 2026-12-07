CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_hotel_offer_relation] (
    [id]                   BIGINT         NULL,
    [offer_no]             VARCHAR (8000) NULL,
    [relation_type]        VARCHAR (8000) NULL,
    [relation_offer_no]    VARCHAR (8000) NULL,
    [check_quantity]       VARCHAR (8000) NULL,
    [effective_start_date] DATETIME2 (6)  NULL,
    [effective_end_date]   DATETIME2 (6)  NULL,
    [min_qty]              INT            NULL,
    [qty_multiplier]       INT            NULL,
    [hotel_constraint]     SMALLINT       NULL,
    [created_at]           DATETIME2 (6)  NULL,
    [updated_at]           DATETIME2 (6)  NULL
);


GO