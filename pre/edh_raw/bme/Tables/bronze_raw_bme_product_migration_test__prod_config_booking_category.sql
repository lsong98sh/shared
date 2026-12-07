CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_config_booking_category] (
    [ID]                    BIGINT         NULL,
    [BOOKING_CATEGORY_CODE] VARCHAR (8000) NULL,
    [BOOKING_CATEGORY_NAME] VARCHAR (8000) NULL,
    [BOOKING_CATEGORY_DESC] VARCHAR (8000) NULL,
    [STATUS]                VARCHAR (8000) NULL,
    [DIS_ORDER]             INT            NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL,
    [UPDATE_TIME]           DATETIME2 (6)  NULL,
    [BOOKING_CATEGORY_TYPE] VARCHAR (8000) NULL,
    [PEAK_PERIOD_SHOW]      INT            NULL
);


GO