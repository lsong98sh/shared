CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_audit_log] (
    [ID]                 INT            NULL,
    [BUSINESS_TYPE]      VARCHAR (8000) NULL,
    [TYPE]               VARCHAR (8000) NULL,
    [TYPE_VALUE]         VARCHAR (8000) NULL,
    [SUB_TYPE]           VARCHAR (8000) NULL,
    [SUB_TYPE_VALUE]     VARCHAR (8000) NULL,
    [FUNC]               VARCHAR (8000) NULL,
    [FUNC_VALUE]         VARCHAR (8000) NULL,
    [FIELD_NAME]         VARCHAR (8000) NULL,
    [FIELD_BEFORE_VALUE] VARCHAR (8000) NULL,
    [FIELD_AFTER_VALUE]  VARCHAR (8000) NULL,
    [MONTH]              INT            NULL,
    [CREATE_TIME]        DATETIME2 (6)  NULL,
    [UPDATE_TIME]        DATETIME2 (6)  NULL,
    [CREATE_BY]          VARCHAR (8000) NULL
);


GO