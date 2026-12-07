CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__age_sub_group] (
    [id]                        BIGINT         NULL,
    [age_sub_group_id]          VARCHAR (8000) NULL,
    [age_sub_group_name]        VARCHAR (8000) NULL,
    [age_sub_group_description] VARCHAR (8000) NULL,
    [age_group_code]            VARCHAR (8000) NULL,
    [min_age]                   SMALLINT       NULL,
    [max_age]                   SMALLINT       NULL,
    [created_at]                DATETIME2 (6)  NULL,
    [updated_at]                DATETIME2 (6)  NULL
);


GO