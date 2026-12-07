CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_hotel_voucher] (
    [ID]                                    BIGINT         NULL,
    [CUSTOMER_ID]                           VARCHAR (8000) NULL,
    [VOUCHER_NO]                            VARCHAR (8000) NULL,
    [VALIDITY_DATE_FROM]                    DATETIME2 (6)  NULL,
    [VALIDITY_DATE_TO]                      DATETIME2 (6)  NULL,
    [FREQUENCY]                             VARCHAR (8000) NULL,
    [FREQUENCY_DATE]                        DATETIME2 (6)  NULL,
    [CAMPAIGN_CODE]                         VARCHAR (8000) NULL,
    [CAMPAIGN_BENEFIT_ID]                   VARCHAR (8000) NULL,
    [STATUS]                                VARCHAR (8000) NULL,
    [CAMPAIGN_VOUCHER_REDEMPTION_ID]        BIGINT         NULL,
    [CAMPAIGN_VOUCHER_REDEMPTION_DETAIL_ID] BIGINT         NULL,
    [USE_FREQUENCY]                         DATETIME2 (6)  NULL,
    [USE_ORDER_ID]                          VARCHAR (8000) NULL,
    [USE_TIME]                              DATETIME2 (6)  NULL,
    [BOOKING_ID]                            VARCHAR (8000) NULL
);


GO