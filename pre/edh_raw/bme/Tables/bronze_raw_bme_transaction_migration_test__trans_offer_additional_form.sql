CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_offer_additional_form] (
    [id]                 BIGINT         NULL,
    [order_no]           VARCHAR (8000) NULL,
    [offer_no]           VARCHAR (8000) NULL,
    [form_template_id]   VARCHAR (8000) NULL,
    [form_template_name] VARCHAR (8000) NULL,
    [form_record_id]     VARCHAR (8000) NULL,
    [receivers]          VARCHAR (8000) NULL,
    [create_time]        DATETIME2 (6)  NULL,
    [update_time]        DATETIME2 (6)  NULL
);


GO