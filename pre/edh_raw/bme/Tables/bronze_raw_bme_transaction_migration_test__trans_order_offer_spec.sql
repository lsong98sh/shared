CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_order_offer_spec] (
    [order_offer_spec_id] BIGINT         NULL,
    [offer_id]            BIGINT         NULL,
    [order_no]            VARCHAR (8000) NULL,
    [sub_order_no]        VARCHAR (8000) NULL,
    [spec_name]           VARCHAR (8000) NULL,
    [spec_value]          VARCHAR (8000) NULL,
    [trans_month]         VARCHAR (8000) NULL,
    [create_time]         DATETIME2 (6)  NULL
);


GO