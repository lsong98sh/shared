CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__sub_order_status_for_void] (
    [id]                        BIGINT         NULL,
    [order_no]                  VARCHAR (8000) NULL,
    [sub_system]                VARCHAR (8000) NULL,
    [confirmation_no]           VARCHAR (8000) NULL,
    [latest_status]             VARCHAR (8000) NULL,
    [can_refund_non_refundable] SMALLINT       NULL,
    [bme_void_status]           VARCHAR (8000) NULL,
    [void_fail_reason]          VARCHAR (8000) NULL,
    [requestor_status]          VARCHAR (8000) NULL,
    [reviewer_status]           VARCHAR (8000) NULL,
    [requested_by]              VARCHAR (8000) NULL,
    [reviewed_by]               VARCHAR (8000) NULL,
    [update_time]               DATETIME2 (6)  NULL
);


GO