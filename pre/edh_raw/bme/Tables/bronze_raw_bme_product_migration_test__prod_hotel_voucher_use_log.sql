CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_hotel_voucher_use_log] (
    [ID]             BIGINT         NULL,
    [CUSTOMER_ID]    VARCHAR (8000) NULL,
    [VOUCHER_NO]     VARCHAR (8000) NULL,
    [CAMPAIGN_CODE]  VARCHAR (8000) NULL,
    [USE_FREQUENCY]  DATETIME2 (6)  NULL,
    [USE_ORDER_ID]   VARCHAR (8000) NULL,
    [CREATE_TIME]    DATETIME2 (6)  NULL,
    [TRANSACTION_ID] VARCHAR (8000) NULL
);


GO