CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__ticket_sub_product_detail] (
    [ID]               BIGINT          NULL,
    [PACKAGE_PLU_CODE] VARCHAR (8000)  NULL,
    [PLU_CODE]         VARCHAR (8000)  NULL,
    [UNIT_PRICE]       DECIMAL (10, 2) NULL,
    [ITEM_QTY]         INT             NULL,
    [CREATED_TIME]     DATETIME2 (6)   NULL,
    [MODIFY_TIME]      DATETIME2 (6)   NULL
);


GO