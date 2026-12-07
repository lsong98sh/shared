CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_galaxy_plu_basic_track] (
    [ID]               BIGINT          NULL,
    [PLU_CODE]         VARCHAR (8000)  NULL,
    [PLU_NAME]         VARCHAR (8000)  NULL,
    [PLU_DESC]         VARCHAR (8000)  NULL,
    [TICKET_SUB_TYPE]  VARCHAR (8000)  NULL,
    [THEME_PARK]       VARCHAR (8000)  NULL,
    [TICKET_TYPE]      VARCHAR (8000)  NULL,
    [AGE_GROUP]        VARCHAR (8000)  NULL,
    [UNIT_PRICE]       DECIMAL (16, 2) NULL,
    [VALIDITY]         INT             NULL,
    [SALE_START_DATE]  DATETIME2 (6)   NULL,
    [SALE_END_DATE]    DATETIME2 (6)   NULL,
    [CREATED_TIME]     DATETIME2 (6)   NULL,
    [MODIFY_TIME]      DATETIME2 (6)   NULL,
    [STATUS]           SMALLINT        NULL,
    [PLU_VERSION]      BIGINT          NULL,
    [PACKAGE_PLU_CODE] VARCHAR (8000)  NULL,
    [PROGRAM_ID]       VARCHAR (8000)  NULL,
    [USER_ID]          VARCHAR (8000)  NULL,
    [GST]              DECIMAL (4, 2)  NULL,
    [EVENT_TYPE_ID]    VARCHAR (8000)  NULL
);


GO