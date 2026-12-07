CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__ticket_product_detail_backup] (
    [ID]               BIGINT         NULL,
    [PLU_CODE]         VARCHAR (8000) NULL,
    [PLU_NAME]         VARCHAR (8000) NULL,
    [PLU_DESC]         VARCHAR (8000) NULL,
    [TICKET_TYPE]      VARCHAR (8000) NULL,
    [TICKET_SUB_TYPE]  VARCHAR (8000) NULL,
    [THEME_PARK]       VARCHAR (8000) NULL,
    [AGE_GROUP]        VARCHAR (8000) NULL,
    [AGE_SUB_GROUP_ID] VARCHAR (8000) NULL,
    [VALIDITY]         INT            NULL,
    [VALIDITY_TO_DATE] DATETIME2 (6)  NULL,
    [VALIDITY_DESC]    VARCHAR (8000) NULL,
    [SALE_START_DATE]  DATETIME2 (6)  NULL,
    [SALE_END_DATE]    DATETIME2 (6)  NULL,
    [STATUS]           SMALLINT       NULL,
    [PACKAGE_PLU_CODE] VARCHAR (8000) NULL,
    [BME_PRODUCT_NO]   VARCHAR (8000) NULL,
    [ORIGIN_ID]        VARCHAR (8000) NULL,
    [CREATED_TIME]     DATETIME2 (6)  NULL,
    [MODIFY_TIME]      DATETIME2 (6)  NULL,
    [ORIGIN_PLU_KIND]  VARCHAR (8000) NULL,
    [UPDATE_FLAG]      SMALLINT       NULL,
    [ADMISSION]        VARCHAR (8000) NULL,
    [EVENT_CODE]       VARCHAR (8000) NULL,
    [group_ticket]     VARCHAR (8000) NULL,
    [max_group_admits] INT            NULL
);


GO