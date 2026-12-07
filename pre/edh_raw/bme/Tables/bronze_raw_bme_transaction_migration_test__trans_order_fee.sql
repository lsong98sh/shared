CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_order_fee] (
    [order_fee_id]       BIGINT         NULL,
    [order_no]           VARCHAR (8000) NULL,
    [sub_order_no]       VARCHAR (8000) NULL,
    [fee_type]           VARCHAR (8000) NULL,
    [fee_amount]         DECIMAL (8, 2) NULL,
    [create_time]        DATETIME2 (6)  NULL,
    [trans_month]        INT            NULL,
    [fee_voucher_amount] DECIMAL (8, 2) NULL,
    [fee_net_amount]     DECIMAL (8, 2) NULL,
    [voucher_code]       VARCHAR (8000) NULL,
    [sub_order_type]     VARCHAR (8000) NULL
);


GO