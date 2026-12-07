CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__bme_access_code] (
    [id]            BIGINT         NULL,
    [access_code]   VARCHAR (8000) NULL,
    [status]        SMALLINT       NULL,
    [validate_from] DATETIME2 (6)  NULL,
    [validate_to]   DATETIME2 (6)  NULL,
    [description]   VARCHAR (8000) NULL,
    [create_time]   DATETIME2 (6)  NULL,
    [update_time]   DATETIME2 (6)  NULL
);


GO