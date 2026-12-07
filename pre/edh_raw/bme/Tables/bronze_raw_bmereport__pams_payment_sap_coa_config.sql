CREATE TABLE [bme].[bronze_raw_bmereport__pams_payment_sap_coa_config] (
    [id]              BIGINT         NULL,
    [payment_gateway] VARCHAR (8000) NULL,
    [card_type]       VARCHAR (8000) NULL,
    [gl_account]      VARCHAR (8000) NULL,
    [profit_center]   VARCHAR (8000) NULL,
    [cost_center]     VARCHAR (8000) NULL,
    [descr]           VARCHAR (8000) NULL,
    [create_time]     DATETIME2 (6)  NULL,
    [updated_time]    DATETIME2 (6)  NULL
);


GO