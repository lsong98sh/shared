CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_voucher_detail] (
    [ID]                         BIGINT         NULL,
    [VOUCHER_NO]                 VARCHAR (8000) NULL,
    [SOURCE]                     VARCHAR (8000) NULL,
    [VALUE]                      VARCHAR (8000) NULL,
    [FACE_VALUE]                 VARCHAR (8000) NULL,
    [DISCOUNT_PERCENTAGE]        VARCHAR (8000) NULL,
    [IS_INCLUSIVE_GST_FLAG]      VARCHAR (8000) NULL,
    [VOUCHER_TYPE_CODE]          VARCHAR (8000) NULL,
    [ITEM_DESCRIPTION]           VARCHAR (8000) NULL,
    [VOUCHER_STATUS]             VARCHAR (8000) NULL,
    [VOUCHER_STATUS_DESCRIPTION] VARCHAR (8000) NULL,
    [MEMBER_NO]                  VARCHAR (8000) NULL,
    [MEMBER_NAME]                VARCHAR (8000) NULL,
    [PROMOTION_CODE]             VARCHAR (8000) NULL,
    [PROMOTION_DESCRIPTION]      VARCHAR (8000) NULL,
    [ITEM_CODE]                  VARCHAR (8000) NULL,
    [EXPIRATION_DATE]            DATETIME2 (6)  NULL,
    [CREATE_TIME]                DATETIME2 (6)  NULL,
    [UPDATE_TIME]                DATETIME2 (6)  NULL
);


GO