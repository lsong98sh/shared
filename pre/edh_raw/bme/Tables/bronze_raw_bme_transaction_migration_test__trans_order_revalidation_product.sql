CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_order_revalidation_product] (
    [id]                    BIGINT         NULL,
    [order_no]              VARCHAR (8000) NULL,
    [rws_reference_no]      VARCHAR (8000) NULL,
    [visual_id]             VARCHAR (8000) NULL,
    [plu_code]              VARCHAR (8000) NULL,
    [plu_description]       VARCHAR (8000) NULL,
    [valid_from]            VARCHAR (8000) NULL,
    [valid_to]              VARCHAR (8000) NULL,
    [plu_name]              VARCHAR (8000) NULL,
    [event_name]            VARCHAR (8000) NULL,
    [package_vid]           VARCHAR (8000) NULL,
    [package_plu]           VARCHAR (8000) NULL,
    [event_start_date_time] VARCHAR (8000) NULL,
    [trans_month]           INT            NULL,
    [create_time]           DATETIME2 (6)  NULL,
    [update_time]           DATETIME2 (6)  NULL,
    [source_plu_code]       VARCHAR (8000) NULL,
    [source_visual_id]      VARCHAR (8000) NULL
);


GO