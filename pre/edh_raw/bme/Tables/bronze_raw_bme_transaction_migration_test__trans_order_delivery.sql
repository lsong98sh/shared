CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_order_delivery] (
    [id]                    BIGINT         NULL,
    [order_no]              VARCHAR (8000) NULL,
    [offer_id]              BIGINT         NULL,
    [trans_month]           INT            NULL,
    [delivery_mode]         VARCHAR (8000) NULL,
    [collection_date]       DATETIME2 (6)  NULL,
    [country]               VARCHAR (8000) NULL,
    [reference_no]          VARCHAR (8000) NULL,
    [first_name]            VARCHAR (8000) NULL,
    [last_name]             VARCHAR (8000) NULL,
    [contact_no]            VARCHAR (8000) NULL,
    [coba_plu]              VARCHAR (8000) NULL,
    [delivery_unit_amount]  DECIMAL (8, 2) NULL,
    [delivery_count]        INT            NULL,
    [delivery_total_amount] DECIMAL (8, 2) NULL,
    [delivery_order_no]     VARCHAR (8000) NULL,
    [create_time]           DATETIME2 (6)  NULL,
    [update_time]           DATETIME2 (6)  NULL,
    [email]                 VARCHAR (8000) NULL,
    [gst]                   DECIMAL (8, 2) NULL
);


GO