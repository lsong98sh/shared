CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_voucher_profile] (
    [ID]                        BIGINT         NULL,
    [SOURCE]                    VARCHAR (8000) NULL,
    [VOUCHER_NO]                VARCHAR (8000) NULL,
    [SOURCE_VOUCHER_TYPE]       VARCHAR (8000) NULL,
    [STATUS]                    VARCHAR (8000) NULL,
    [REVERSION]                 BIGINT         NULL,
    [VALUE]                     VARCHAR (8000) NULL,
    [CREATE_TIME]               DATETIME2 (6)  NULL,
    [UPDATE_TIME]               DATETIME2 (6)  NULL,
    [THIRD_PART_TRANSACTION_ID] VARCHAR (8000) NULL
);


GO