CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_hotel_campaign] (
    [ID]                     INT            NULL,
    [CAMPAIGN_CODE]          VARCHAR (8000) NULL,
    [CAMPAIGN_NAME]          VARCHAR (8000) NULL,
    [CAMPAIGN_TYPE]          VARCHAR (8000) NULL,
    [STATUS]                 VARCHAR (8000) NULL,
    [DESCRIPTION]            VARCHAR (8000) NULL,
    [EFFECTIVE_DATE_FROM]    DATETIME2 (6)  NULL,
    [EFFECTIVE_DATE_TO]      DATETIME2 (6)  NULL,
    [CREATE_TIME]            DATETIME2 (6)  NULL,
    [UPDATE_TIME]            DATETIME2 (6)  NULL,
    [TOKEN_ENTITLEMENT_FLAG] DECIMAL (20)   NULL,
    [EARNING_START_TIME]     DATETIME2 (6)  NULL,
    [EARNING_END_TIME]       DATETIME2 (6)  NULL
);


GO