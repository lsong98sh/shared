CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__bme_reports_scheduler_trigger_log] (
    [id]               BIGINT         NULL,
    [report_type]      VARCHAR (8000) NULL,
    [job_handler_name] VARCHAR (8000) NULL,
    [trggier_time]     DATETIME2 (6)  NULL,
    [is_success]       SMALLINT       NULL,
    [created_at]       DATETIME2 (6)  NULL,
    [updated_at]       DATETIME2 (6)  NULL
);


GO