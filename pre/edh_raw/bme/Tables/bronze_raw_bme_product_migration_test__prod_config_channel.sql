CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_config_channel] (
    [ID]            BIGINT         NULL,
    [CHANNEL]       VARCHAR (8000) NULL,
    [STATUS]        VARCHAR (8000) NULL,
    [DESCRIPTION]   VARCHAR (8000) NULL,
    [CREATE_TIME]   DATETIME2 (6)  NULL,
    [UPDATE_TIME]   DATETIME2 (6)  NULL,
    [STOCK_LOCK]    VARCHAR (8000) NULL,
    [BUSINESS_FLOW] VARCHAR (8000) NULL,
    [IS_NON_GAMING] SMALLINT       NULL,
    [IS_GAMING]     SMALLINT       NULL
);


GO