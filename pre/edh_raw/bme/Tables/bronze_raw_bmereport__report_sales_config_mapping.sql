CREATE TABLE [bme].[bronze_raw_bmereport__report_sales_config_mapping] (
    [id]           BIGINT         NULL,
    [type_code]    BIGINT         NULL,
    [mapping_from] VARCHAR (8000) NULL,
    [mapping_to]   VARCHAR (8000) NULL,
    [status]       INT            NULL,
    [create_time]  DATETIME2 (6)  NULL,
    [update_time]  DATETIME2 (6)  NULL,
    [remark]       VARCHAR (8000) NULL
);


GO