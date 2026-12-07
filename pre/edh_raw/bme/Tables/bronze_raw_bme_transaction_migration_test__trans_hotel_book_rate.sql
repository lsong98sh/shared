CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_hotel_book_rate] (
    [ID]            BIGINT          NULL,
    [BOOK_ID]       VARCHAR (8000)  NULL,
    [RATE_CODE]     VARCHAR (8000)  NULL,
    [CAMPAIGN_CODE] VARCHAR (8000)  NULL,
    [RATES]         DECIMAL (10, 2) NULL,
    [CREATE_DATE]   DATETIME2 (6)   NULL
);


GO