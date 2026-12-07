CREATE TABLE [simphony].[guest_check_tax_versions] (
    [tax_key]             VARCHAR (8000)  NULL,
    [check_key]           VARCHAR (8000)  NULL,
    [org_identifier]      VARCHAR (8000)  NULL,
    [loc_ref]             VARCHAR (8000)  NULL,
    [guest_check_id]      VARCHAR (8000)  NULL,
    [tax_num]             BIGINT          NULL,
    [tax_type]            BIGINT          NULL,
    [is_inclusive_tax]    BIT             NULL,
    [tax_rate]            DECIMAL (19, 4) NULL,
    [tax_collected_total] DECIMAL (19, 4) NULL,
    [taxable_sales_total] DECIMAL (19, 4) NULL,
    [tax_exempt_total]    DECIMAL (19, 4) NULL,
    [extracted_at_utc]    DATETIME2 (6)   NULL,
    [open_business_date]  DATE            NULL,
    [bronze_file]         VARCHAR (8000)  NULL,
    [version_key]         VARCHAR (8000)  NULL,
    [source_file]         VARCHAR (8000)  NULL,
    [raw_json]            VARCHAR (8000)  NULL,
    [source_updated_utc]  DATETIME2 (6)   NULL
);


GO