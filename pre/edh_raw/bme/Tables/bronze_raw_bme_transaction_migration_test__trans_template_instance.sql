CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_template_instance] (
    [instance_id]     BIGINT         NULL,
    [order_no]        VARCHAR (8000) NULL,
    [tpl_id]          INT            NULL,
    [node_step]       INT            NULL,
    [exec_result]     VARCHAR (8000) NULL,
    [exec_message]    VARCHAR (8000) NULL,
    [trans_month]     VARCHAR (8000) NULL,
    [create_time]     DATETIME2 (6)  NULL,
    [rollback_status] VARCHAR (8000) NULL,
    [update_time]     DATETIME2 (6)  NULL
);


GO