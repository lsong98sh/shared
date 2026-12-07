CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_promo_code_info] (
    [id]                    INT             NULL,
    [promo_code_identifier] VARCHAR (8000)  NULL,
    [promo_code_desc]       VARCHAR (8000)  NULL,
    [cost_center]           VARCHAR (8000)  NULL,
    [promo_code_status]     INT             NULL,
    [promo_code_start_date] DATETIME2 (6)   NULL,
    [promo_code_end_date]   DATETIME2 (6)   NULL,
    [applicable_to]         VARCHAR (8000)  NULL,
    [promo_code_type]       VARCHAR (8000)  NULL,
    [discount_type]         VARCHAR (8000)  NULL,
    [discount_value]        DECIMAL (10, 2) NULL,
    [stock_quantity]        INT             NULL,
    [createTime]            DATETIME2 (6)   NULL,
    [updateTime]            DATETIME2 (6)   NULL,
    [createdBy]             VARCHAR (8000)  NULL,
    [updatedBy]             VARCHAR (8000)  NULL
);


GO