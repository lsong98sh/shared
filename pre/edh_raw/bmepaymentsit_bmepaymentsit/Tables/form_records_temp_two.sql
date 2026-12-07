CREATE TABLE [bmepaymentsit_bmepaymentsit].[form_records_temp_two] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [id]                    BIGINT         NULL,
    [form_external_id]      VARCHAR (8000) NULL,
    [form_template_id]      VARCHAR (8000) NULL,
    [form_template_name]    VARCHAR (8000) NULL,
    [form_template_version] VARCHAR (8000) NULL,
    [customer_id]           VARCHAR (8000) NULL,
    [customer_type]         VARCHAR (8000) NULL,
    [channel]               VARCHAR (8000) NULL,
    [submission_date_time]  DATETIME2 (6)  NULL,
    [generated_date_time]   DATETIME2 (6)  NULL,
    [created_at]            DATETIME2 (6)  NULL,
    [updated_at]            DATETIME2 (6)  NULL
);


GO