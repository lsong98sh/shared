CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_form_records_temp_two] (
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