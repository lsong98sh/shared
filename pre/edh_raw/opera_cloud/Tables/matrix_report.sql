CREATE TABLE [opera_cloud].[matrix_report] (
    [framework_source_name]  VARCHAR (8000) NULL,
    [framework_created_eid]  BIGINT         NULL,
    [framework_updated_eid]  BIGINT         NULL,
    [framework_updated_at]   DATETIME2 (6)  NULL,
    [vertical_order]         BIGINT         NULL,
    [vertical_code]          VARCHAR (8000) NULL,
    [vertical_description]   VARCHAR (8000) NULL,
    [print_line_yn]          VARCHAR (8000) NULL,
    [is_total_yn]            VARCHAR (8000) NULL,
    [value_order]            BIGINT         NULL,
    [value_code]             VARCHAR (8000) NULL,
    [value_description]      VARCHAR (8000) NULL,
    [horizontal_order]       BIGINT         NULL,
    [horizontal_code]        VARCHAR (8000) NULL,
    [horizontal_description] VARCHAR (8000) NULL,
    [amount_format_type]     VARCHAR (8000) NULL,
    [formatted_amount]       BIGINT         NULL,
    [amount]                 BIGINT         NULL,
    [amount_format_mask]     VARCHAR (8000) NULL,
    [cf_logo]                VARCHAR (8000) NULL,
    [cf_hortypedesc]         VARCHAR (8000) NULL,
    [cf_vertypedesc]         VARCHAR (8000) NULL
);


GO