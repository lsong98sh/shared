CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_email_send_history] (
    [id]            BIGINT         NULL,
    [sender]        VARCHAR (8000) NULL,
    [order_no]      VARCHAR (8000) NULL,
    [email_address] VARCHAR (8000) NULL,
    [type]          VARCHAR (8000) NULL,
    [status]        INT            NULL,
    [retry_count]   INT            NULL,
    [create_time]   DATETIME2 (6)  NULL,
    [update_time]   DATETIME2 (6)  NULL
);


GO