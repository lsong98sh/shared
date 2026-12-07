CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_offer_price_define] (
    [ID]              BIGINT         NULL,
    [OFFER_NO]        VARCHAR (8000) NULL,
    [PROD_NO]         VARCHAR (8000) NULL,
    [RULE_ID]         VARCHAR (8000) NULL,
    [PIECE]           BIGINT         NULL,
    [PRICE]           VARCHAR (8000) NULL,
    [DISCOUNT_AMOUNT] VARCHAR (8000) NULL,
    [DYNAMIC]         SMALLINT       NULL,
    [CREATE_TIME]     DATETIME2 (6)  NULL,
    [UPDATE_TIME]     DATETIME2 (6)  NULL,
    [LAST_TYPE]       VARCHAR (8000) NULL
);


GO