CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_galaxy_offline_order_customer] (
    [id]          BIGINT         NULL,
    [order_no]    VARCHAR (8000) NULL,
    [trans_month] INT            NULL,
    [agent_id]    VARCHAR (8000) NULL,
    [first_name]  VARCHAR (8000) NULL,
    [last_name]   VARCHAR (8000) NULL,
    [create_time] DATETIME2 (6)  NULL,
    [update_time] DATETIME2 (6)  NULL
);


GO