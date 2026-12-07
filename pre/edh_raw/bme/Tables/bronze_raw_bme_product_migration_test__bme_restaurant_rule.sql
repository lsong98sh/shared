CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_restaurant_rule] (
    [id]             BIGINT          NULL,
    [name]           VARCHAR (8000)  NULL,
    [description]    VARCHAR (8000)  NULL,
    [number_of_pax]  INT             NULL,
    [deposit_amount] DECIMAL (10, 2) NULL,
    [week_days]      VARCHAR (8000)  NULL,
    [date_ranges]    VARCHAR (8000)  NULL,
    [create_time]    DATETIME2 (6)   NULL,
    [update_time]    DATETIME2 (6)   NULL
);


GO