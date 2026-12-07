CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__bme_sap_coa_config] (
    [id]            BIGINT         NULL,
    [theme_park]    VARCHAR (8000) NULL,
    [gl_account]    VARCHAR (8000) NULL,
    [profit_center] VARCHAR (8000) NULL,
    [cost_center]   VARCHAR (8000) NULL,
    [descr]         VARCHAR (8000) NULL,
    [create_time]   DATETIME2 (6)  NULL,
    [updated_time]  DATETIME2 (6)  NULL
);


GO