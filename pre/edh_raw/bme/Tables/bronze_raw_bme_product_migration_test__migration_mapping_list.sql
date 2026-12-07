CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__migration_mapping_list] (
    [UUID]            BIGINT         NULL,
    [IMPACTED_TABLE]  VARCHAR (8000) NULL,
    [IMPACTED_COLUMN] VARCHAR (8000) NULL,
    [CXM_VALUE]       VARCHAR (8000) NULL,
    [BME_VALUE]       VARCHAR (8000) NULL,
    [IS_NEW_DATA]     SMALLINT       NULL
);


GO