CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_offer_profile] (
    [ID]                      BIGINT         NULL,
    [OFFER_NO]                VARCHAR (8000) NULL,
    [OFFER_TYPE]              VARCHAR (8000) NULL,
    [OFFER_NAME]              VARCHAR (8000) NULL,
    [STATUS]                  VARCHAR (8000) NULL,
    [CONTENT_ID]              VARCHAR (8000) NULL,
    [CREATE_TIME]             DATETIME2 (6)  NULL,
    [VALID_DATE_FROM]         DATETIME2 (6)  NULL,
    [VALID_DATE_TO]           DATETIME2 (6)  NULL,
    [PUBLISH_TIME]            DATETIME2 (6)  NULL,
    [UNPUBLISH_TIME]          DATETIME2 (6)  NULL,
    [CREATE_BY]               VARCHAR (8000) NULL,
    [PRE_PRICE]               DECIMAL (8, 2) NULL,
    [OFFER_IDENTIFIER]        VARCHAR (8000) NULL,
    [PUBLISH_FLAG]            VARCHAR (8000) NULL,
    [ADVANCE_VALID_DATE_FROM] DATETIME2 (6)  NULL,
    [ADVANCE_VALID_DATE_TO]   DATETIME2 (6)  NULL,
    [UPDATE_TIME]             DATETIME2 (6)  NULL,
    [OFFER_MASK]              VARCHAR (8000) NULL,
    [FINISHED]                VARCHAR (8000) NULL,
    [OFFER_DESCRIPTION]       VARCHAR (8000) NULL,
    [SALE_START_DATE]         DATETIME2 (6)  NULL,
    [SALE_END_DATE]           DATETIME2 (6)  NULL,
    [ticket_from]             VARCHAR (8000) NULL
);


GO