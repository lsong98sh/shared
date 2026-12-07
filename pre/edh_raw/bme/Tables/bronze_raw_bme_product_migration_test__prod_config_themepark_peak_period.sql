CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_config_themepark_peak_period] (
    [ID]              BIGINT         NULL,
    [THEME_PARK_CODE] VARCHAR (8000) NULL,
    [START_DATE]      DATETIME2 (6)  NULL,
    [END_DATE]        DATETIME2 (6)  NULL,
    [LEGEND_ID]       BIGINT         NULL,
    [REMARKS]         VARCHAR (8000) NULL,
    [PERIOD_STATUS]   INT            NULL,
    [COMPANY_CODE]    VARCHAR (8000) NULL,
    [CREATE_BY]       VARCHAR (8000) NULL,
    [CREATE_TIME]     DATETIME2 (6)  NULL,
    [UPDATE_TIME]     DATETIME2 (6)  NULL
);


GO