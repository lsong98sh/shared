CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__epass_onsite_media] (
    [id]                      BIGINT         NULL,
    [e_pass_onsite_record_id] BIGINT         NULL,
    [media_codes]             VARCHAR (8000) NULL,
    [product_code]            VARCHAR (8000) NULL,
    [product_id]              VARCHAR (8000) NULL,
    [product_name]            VARCHAR (8000) NULL,
    [date_from]               VARCHAR (8000) NULL,
    [date_to]                 VARCHAR (8000) NULL,
    [create_time]             DATETIME2 (6)  NULL,
    [theme_park_code]         VARCHAR (8000) NULL
);


GO