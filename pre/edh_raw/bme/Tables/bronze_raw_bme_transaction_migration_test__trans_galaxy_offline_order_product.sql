CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_galaxy_offline_order_product] (
    [id]                  BIGINT         NULL,
    [order_no]            VARCHAR (8000) NULL,
    [trans_month]         INT            NULL,
    [plu_code]            VARCHAR (8000) NULL,
    [plu_description]     VARCHAR (8000) NULL,
    [quantity]            VARCHAR (8000) NULL,
    [unit_price]          VARCHAR (8000) NULL,
    [themepark]           VARCHAR (8000) NULL,
    [validity_start_time] DATETIME2 (6)  NULL,
    [parent_plu_code]     VARCHAR (8000) NULL,
    [create_time]         DATETIME2 (6)  NULL,
    [update_time]         DATETIME2 (6)  NULL
);


GO