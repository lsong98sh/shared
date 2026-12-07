CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_offer_relation] (
    [ID]                    BIGINT         NULL,
    [OFFER_NO]              VARCHAR (8000) NULL,
    [RELATION_TYPE]         VARCHAR (8000) NULL,
    [RELATION_OFFER_NO]     VARCHAR (8000) NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL,
    [CHECK_QUANTITY]        VARCHAR (8000) NULL,
    [ALLOW_VOUCHER]         VARCHAR (8000) NULL,
    [EFFECTIVE_DATE_FROM]   DATETIME2 (6)  NULL,
    [EFFECTIVE_DATE_TO]     DATETIME2 (6)  NULL,
    [MIN_TICKET_QTY]        INT            NULL,
    [QTY_MULTIPLIER]        INT            NULL,
    [THEME_PARK_CONSTRAINT] VARCHAR (8000) NULL
);


GO