CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_sub_order_product_spec_sharding_20] (
    [sub_order_prod_spec_id] BIGINT         NULL,
    [sub_order_prod_id]      BIGINT         NULL,
    [order_no]               VARCHAR (8000) NULL,
    [sub_order_no]           VARCHAR (8000) NULL,
    [product_no]             VARCHAR (8000) NULL,
    [spec_name]              VARCHAR (8000) NULL,
    [spec_value]             VARCHAR (8000) NULL,
    [trans_month]            INT            NULL,
    [create_time]            DATETIME2 (6)  NULL
);


GO