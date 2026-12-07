CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__epass_online_record] (
    [id]                 BIGINT         NULL,
    [order_no]           VARCHAR (8000) NULL,
    [email]              VARCHAR (8000) NULL,
    [registration_count] INT            NULL,
    [guest_name]         VARCHAR (8000) NULL,
    [status]             INT            NULL,
    [create_time]        DATETIME2 (6)  NULL,
    [updated_time]       DATETIME2 (6)  NULL,
    [ta_id]              BIGINT         NULL,
    [main_ta_id]         BIGINT         NULL
);


GO