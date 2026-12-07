CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_sub_order_product] (
    [sub_order_prod_id]        BIGINT          NULL,
    [parent_sub_order_prod_id] BIGINT          NULL,
    [offer_id]                 BIGINT          NULL,
    [order_no]                 VARCHAR (8000)  NULL,
    [sub_order_no]             VARCHAR (8000)  NULL,
    [offer_type]               VARCHAR (8000)  NULL,
    [offer_no]                 VARCHAR (8000)  NULL,
    [product_no]               VARCHAR (8000)  NULL,
    [product_type]             VARCHAR (8000)  NULL,
    [product_name]             VARCHAR (8000)  NULL,
    [product_qty]              INT             NULL,
    [product_chanel]           VARCHAR (8000)  NULL,
    [product_basic_price]      DECIMAL (8, 2)  NULL,
    [origin_price]             DECIMAL (8, 2)  NULL,
    [trans_month]              INT             NULL,
    [inure_time]               DATETIME2 (6)   NULL,
    [comment]                  VARCHAR (8000)  NULL,
    [expire_time]              DATETIME2 (6)   NULL,
    [create_time]              DATETIME2 (6)   NULL,
    [product_mark]             SMALLINT        NULL,
    [discount_amount]          DECIMAL (10, 2) NULL
);


GO