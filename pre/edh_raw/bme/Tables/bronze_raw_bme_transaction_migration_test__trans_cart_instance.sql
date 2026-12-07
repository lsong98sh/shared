CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_cart_instance] (
    [instance_id]       BIGINT         NULL,
    [cart_id]           BIGINT         NULL,
    [offer_no]          VARCHAR (8000) NULL,
    [offer_json_object] VARCHAR (8000) NULL,
    [create_time]       DATETIME2 (6)  NULL,
    [status]            VARCHAR (8000) NULL,
    [update_time]       DATETIME2 (6)  NULL
);


GO