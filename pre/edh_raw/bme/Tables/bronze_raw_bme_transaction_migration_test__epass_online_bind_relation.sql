CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__epass_online_bind_relation] (
    [id]            BIGINT         NULL,
    [order_no]      VARCHAR (8000) NULL,
    [offer_no]      VARCHAR (8000) NULL,
    [product_no]    VARCHAR (8000) NULL,
    [product_name]  VARCHAR (8000) NULL,
    [media_codes]   VARCHAR (8000) NULL,
    [epass_info_id] BIGINT         NULL,
    [create_time]   DATETIME2 (6)  NULL,
    [updated_time]  DATETIME2 (6)  NULL,
    [date_from]     VARCHAR (8000) NULL,
    [date_to]       VARCHAR (8000) NULL
);


GO