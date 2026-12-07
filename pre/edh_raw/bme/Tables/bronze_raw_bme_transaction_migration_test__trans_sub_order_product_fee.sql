CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_sub_order_product_fee] (
    [subs_order_prod_fee_id] BIGINT         NULL,
    [sub_order_prod_id]      BIGINT         NULL,
    [order_no]               VARCHAR (8000) NULL,
    [sub_order_no]           VARCHAR (8000) NULL,
    [offer_id]               VARCHAR (8000) NULL,
    [product_no]             VARCHAR (8000) NULL,
    [fee_type]               VARCHAR (8000) NULL,
    [fee_amount]             DECIMAL (8, 2) NULL,
    [fee_currency]           VARCHAR (8000) NULL,
    [fee_discount_rate]      DECIMAL (3, 2) NULL,
    [fee_discount_amount]    DECIMAL (8, 2) NULL,
    [tax_rate]               DECIMAL (5, 3) NULL,
    [tax_amount]             DECIMAL (8, 2) NULL,
    [trans_month]            INT            NULL,
    [create_time]            DATETIME2 (6)  NULL,
    [fee_voucher_amount]     DECIMAL (8, 2) NULL,
    [fee_net_amount]         DECIMAL (8, 2) NULL,
    [voucher_code]           VARCHAR (8000) NULL
);


GO