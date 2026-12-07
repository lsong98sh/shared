CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_order_utm_record] (
    [id]            BIGINT         NULL,
    [order_no]      VARCHAR (8000) NULL,
    [utm_source]    VARCHAR (8000) NULL,
    [utm_campaign]  VARCHAR (8000) NULL,
    [utm_term]      VARCHAR (8000) NULL,
    [utm_content]   VARCHAR (8000) NULL,
    [utm_medium]    VARCHAR (8000) NULL,
    [utm_network]   VARCHAR (8000) NULL,
    [utm_placement] VARCHAR (8000) NULL,
    [create_time]   DATETIME2 (6)  NULL
);


GO